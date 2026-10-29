
/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

003322f0 <BG_HasPerk(playerState_s*, unsigned int)>:
  3322f0: a9bd7bfd     	stp	x29, x30, [sp, #-0x30]!
  3322f4: 910003fd     	mov	x29, sp
  3322f8: b9001fe0     	str	w0, [sp, #0x1c]
  3322fc: b9001be1     	str	w1, [sp, #0x18]
  332300: b9401be0     	ldr	w0, [sp, #0x18]
  332304: 12001c00     	and	w0, w0, #0xff
  332308: 12001000     	and	w0, w0, #0x1f
  33230c: 52800021     	mov	w1, #0x1                // =1
  332310: 1ac02020     	lsl	w0, w1, w0
  332314: 2a0003e2     	mov	w2, w0
  332318: b9401be0     	ldr	w0, [sp, #0x18]
  33231c: 13057c00     	asr	w0, w0, #5
  332320: b9401fe1     	ldr	w1, [sp, #0x1c]
  332324: 11054000     	add	w0, w0, #0x150
  332328: 531e7400     	lsl	w0, w0, #2
  33232c: 93407c00     	sxtw	x0, w0
  332330: 8b000020     	add	x0, x1, x0
  332334: b9400800     	ldr	w0, [x0, #0x8]
  332338: 0a000040     	and	w0, w2, w0
  33233c: 7100001f     	cmp	w0, #0x0
  332340: 54000060     	b.eq	0x33234c <BG_HasPerk(playerState_s*, unsigned int)+0x5c>
  332344: 52800020     	mov	w0, #0x1                // =1
  332348: 14000009     	b	0x33236c <BG_HasPerk(playerState_s*, unsigned int)+0x7c>
  33234c: b9401fe0     	ldr	w0, [sp, #0x1c]
  332350: 97fea7da     	bl	0x2dc2b8 <BG_GetViewmodelWeaponIndex(playerState_s*)>
  332354: b9002be0     	str	w0, [sp, #0x28]
  332358: b9401be1     	ldr	w1, [sp, #0x18]
  33235c: b9402be0     	ldr	w0, [sp, #0x28]
  332360: 97fe2974     	bl	0x2bc930 <BG_WeaponHasPerk(Weapon, unsigned int)>
  332364: 3900bfe0     	strb	w0, [sp, #0x2f]
  332368: 3940bfe0     	ldrb	w0, [sp, #0x2f]
  33236c: a8c37bfd     	ldp	x29, x30, [sp], #0x30
  332370: d65f03c0     	ret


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

009aa708 <Dvar_SetA_f()>:
  9aa708: a9be7bfd     	stp	x29, x30, [sp, #-0x20]!
  9aa70c: 910003fd     	mov	x29, sp
  9aa710: 97fffa6c     	bl	0x9a90c0 <Cmd_Argc()>
  9aa714: 7100081f     	cmp	w0, #0x2
  9aa718: 1a9fc7e0     	cset	w0, le
  9aa71c: 12001c00     	and	w0, w0, #0xff
  9aa720: 12000000     	and	w0, w0, #0x1
  9aa724: 7100001f     	cmp	w0, #0x0
  9aa728: 540000c0     	b.eq	0x9aa740 <Dvar_SetA_f()+0x38>
  9aa72c: d00041a0     	adrp	x0, 0x11e0000 <NAN+0x30>
  9aa730: 11112001     	add	w1, w0, #0x448
  9aa734: 52800000     	mov	w0, #0x0                // =0
  9aa738: 97fd37ab     	bl	0x8f85e4 <Com_Printf(int, char*, ...)>
  9aa73c: 14000017     	b	0x9aa798 <Dvar_SetA_f()+0x90>
  9aa740: 97ffffc2     	bl	0x9aa648 <Dvar_Set_f()>
  9aa744: 97fffa5f     	bl	0x9a90c0 <Cmd_Argc()>
  9aa748: 7100041f     	cmp	w0, #0x1
  9aa74c: 1a9fd7e0     	cset	w0, gt
  9aa750: 12001c00     	and	w0, w0, #0xff
  9aa754: 12000000     	and	w0, w0, #0x1
  9aa758: 7100001f     	cmp	w0, #0x0
  9aa75c: 540001c0     	b.eq	0x9aa794 <Dvar_SetA_f()+0x8c>
  9aa760: 52800020     	mov	w0, #0x1                // =1
  9aa764: 97e60e42     	bl	0x32e06c <Cmd_Argv(int)>
  9aa768: 2a0003e0     	mov	w0, w0
  9aa76c: 97ffeec6     	bl	0x9a6284 <Dvar_FindVar(char*)>
  9aa770: b9001fe0     	str	w0, [sp, #0x1c]
  9aa774: b9401fe0     	ldr	w0, [sp, #0x1c]
  9aa778: 7100001f     	cmp	w0, #0x0
  9aa77c: 540000c0     	b.eq	0x9aa794 <Dvar_SetA_f()+0x8c>
  9aa780: b9401fe0     	ldr	w0, [sp, #0x1c]
  9aa784: b9400c00     	ldr	w0, [x0, #0xc]
  9aa788: 32000001     	orr	w1, w0, #0x1
  9aa78c: b9401fe0     	ldr	w0, [sp, #0x1c]
  9aa790: b9000c01     	str	w1, [x0, #0xc]
  9aa794: d503201f     	nop
  9aa798: a8c27bfd     	ldp	x29, x30, [sp], #0x20
  9aa79c: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

009166ec <GetVariable(int, unsigned int, unsigned int)>:
  9166ec: a9bd7bfd     	stp	x29, x30, [sp, #-0x30]!
  9166f0: 910003fd     	mov	x29, sp
  9166f4: b9001fe0     	str	w0, [sp, #0x1c]
  9166f8: b9001be1     	str	w1, [sp, #0x18]
  9166fc: b90017e2     	str	w2, [sp, #0x14]
  916700: b0007f41     	adrp	x1, 0x18ff000 <_GLOBAL_OFFSET_TABLE_+0x2a98>
  916704: b946f421     	ldr	w1, [x1, #0x6f4]
  916708: b9401fe0     	ldr	w0, [sp, #0x1c]
  91670c: 53175800     	lsl	w0, w0, #9
  916710: 11040000     	add	w0, w0, #0x100
  916714: 93407c00     	sxtw	x0, w0
  916718: b8606820     	ldr	w0, [x1, x0]
  91671c: b9002be0     	str	w0, [sp, #0x28]
  916720: b9401be0     	ldr	w0, [sp, #0x18]
  916724: 53103c01     	lsl	w1, w0, #16
  916728: b94017e0     	ldr	w0, [sp, #0x14]
  91672c: 53087c00     	lsr	w0, w0, #8
  916730: 2a000020     	orr	w0, w1, w0
  916734: b90027e0     	str	w0, [sp, #0x24]
  916738: b9401be1     	ldr	w1, [sp, #0x18]
  91673c: 52800ca0     	mov	w0, #0x65               // =101
  916740: 1b007c21     	mul	w1, w1, w0
  916744: b94017e0     	ldr	w0, [sp, #0x14]
  916748: 0b000020     	add	w0, w1, w0
  91674c: 12003800     	and	w0, w0, #0x7fff
  916750: 531f7800     	lsl	w0, w0, #1
  916754: b9402be1     	ldr	w1, [sp, #0x28]
  916758: 0b000020     	add	w0, w1, w0
  91675c: 2a0003e0     	mov	w0, w0
  916760: b94027e2     	ldr	w2, [sp, #0x24]
  916764: 2a0003e1     	mov	w1, w0
  916768: b9401fe0     	ldr	w0, [sp, #0x1c]
  91676c: 97f7d786     	bl	0x70c584 <FindVariableIndexInternal2(int, unsigned short*, unsigned int)>
  916770: 79005fe0     	strh	w0, [sp, #0x2e]
  916774: 79405fe0     	ldrh	w0, [sp, #0x2e]
  916778: 7100001f     	cmp	w0, #0x0
  91677c: 54000241     	b.ne	0x9167c4 <GetVariable(int, unsigned int, unsigned int)+0xd8>
  916780: b9401be1     	ldr	w1, [sp, #0x18]
  916784: 52800ca0     	mov	w0, #0x65               // =101
  916788: 1b007c21     	mul	w1, w1, w0
  91678c: b94017e0     	ldr	w0, [sp, #0x14]
  916790: 0b000020     	add	w0, w1, w0
  916794: 12003800     	and	w0, w0, #0x7fff
  916798: 531f7800     	lsl	w0, w0, #1
  91679c: b9402be1     	ldr	w1, [sp, #0x28]
  9167a0: 0b000020     	add	w0, w1, w0
  9167a4: 2a0003e0     	mov	w0, w0
  9167a8: b94027e4     	ldr	w4, [sp, #0x24]
  9167ac: 2a0003e3     	mov	w3, w0
  9167b0: b94017e2     	ldr	w2, [sp, #0x14]
  9167b4: b9401be1     	ldr	w1, [sp, #0x18]
  9167b8: b9401fe0     	ldr	w0, [sp, #0x1c]
  9167bc: 97f92926     	bl	0x760c54 <GetNewVariableIndexInternal2(int, unsigned int, unsigned int, unsigned short*, unsigned int)>
  9167c0: 79005fe0     	strh	w0, [sp, #0x2e]
  9167c4: 79405fe0     	ldrh	w0, [sp, #0x2e]
  9167c8: a8c37bfd     	ldp	x29, x30, [sp], #0x30
  9167cc: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

004cfb50 <Scr_GetDvar(int, VariableValue*)>:
  4cfb50: a9ba7bfd     	stp	x29, x30, [sp, #-0x60]!
  4cfb54: 910003fd     	mov	x29, sp
  4cfb58: b9001fe0     	str	w0, [sp, #0x1c]
  4cfb5c: b9001be1     	str	w1, [sp, #0x18]
  4cfb60: b9401be0     	ldr	w0, [sp, #0x18]
  4cfb64: b9400000     	ldr	w0, [x0]
  4cfb68: b9005be0     	str	w0, [sp, #0x58]
  4cfb6c: b9405be0     	ldr	w0, [sp, #0x58]
  4cfb70: 71001c1f     	cmp	w0, #0x7
  4cfb74: 54000541     	b.ne	0x4cfc1c <Scr_GetDvar(int, VariableValue*)+0xcc>
  4cfb78: d503201f     	nop
  4cfb7c: 14000002     	b	0x4cfb84 <Scr_GetDvar(int, VariableValue*)+0x34>
  4cfb80: d503201f     	nop
  4cfb84: b9401be0     	ldr	w0, [sp, #0x18]
  4cfb88: b9400400     	ldr	w0, [x0, #0x4]
  4cfb8c: b9005be0     	str	w0, [sp, #0x58]
  4cfb90: b9405be0     	ldr	w0, [sp, #0x58]
  4cfb94: 940879a7     	bl	0x6ee230 <Dvar_FindMalleableVar(int)>
  4cfb98: b90053e0     	str	w0, [sp, #0x50]
  4cfb9c: b94053e0     	ldr	w0, [sp, #0x50]
  4cfba0: 7100001f     	cmp	w0, #0x0
  4cfba4: 54000d80     	b.eq	0x4cfd54 <Scr_GetDvar(int, VariableValue*)+0x204>
  4cfba8: b94053e0     	ldr	w0, [sp, #0x50]
  4cfbac: 11006000     	add	w0, w0, #0x18
  4cfbb0: 2a0003e0     	mov	w0, w0
  4cfbb4: 11002000     	add	w0, w0, #0x8
  4cfbb8: 2a0003e0     	mov	w0, w0
  4cfbbc: f9400000     	ldr	x0, [x0]
  4cfbc0: d360fc01     	lsr	x1, x0, #32
  4cfbc4: 9100a3e0     	add	x0, sp, #0x28
  4cfbc8: 11003000     	add	w0, w0, #0xc
  4cfbcc: 2a0003e0     	mov	w0, w0
  4cfbd0: b9000001     	str	w1, [x0]
  4cfbd4: b94053e0     	ldr	w0, [sp, #0x50]
  4cfbd8: 11006000     	add	w0, w0, #0x18
  4cfbdc: 2a0003e1     	mov	w1, w0
  4cfbe0: 9100e3e0     	add	x0, sp, #0x38
  4cfbe4: 97f946f0     	bl	0x3217a4 <ghidra_bytes<12>::ghidra_bytes(unsigned char const (&) [12])>
  4cfbe8: 9100a3e0     	add	x0, sp, #0x28
  4cfbec: 2a0003e0     	mov	w0, w0
  4cfbf0: aa0003e1     	mov	x1, x0
  4cfbf4: 9100e3e0     	add	x0, sp, #0x38
  4cfbf8: f9400002     	ldr	x2, [x0]
  4cfbfc: b9400800     	ldr	w0, [x0, #0x8]
  4cfc00: f9000022     	str	x2, [x1]
  4cfc04: b9000820     	str	w0, [x1, #0x8]
  4cfc08: a9428be1     	ldp	x1, x2, [sp, #0x28]
  4cfc0c: b94053e0     	ldr	w0, [sp, #0x50]
  4cfc10: 9408897b     	bl	0x6f21fc <Dvar_ValueToString(dvar_t*, DvarValue)>
  4cfc14: b9005fe0     	str	w0, [sp, #0x5c]
  4cfc18: 14000052     	b	0x4cfd60 <Scr_GetDvar(int, VariableValue*)+0x210>
  4cfc1c: b9405be0     	ldr	w0, [sp, #0x58]
  4cfc20: 7100141f     	cmp	w0, #0x5
  4cfc24: 540003a0     	b.eq	0x4cfc98 <Scr_GetDvar(int, VariableValue*)+0x148>
  4cfc28: b9405be0     	ldr	w0, [sp, #0x58]
  4cfc2c: 7100081f     	cmp	w0, #0x2
  4cfc30: 54000340     	b.eq	0x4cfc98 <Scr_GetDvar(int, VariableValue*)+0x148>
  4cfc34: 9000a1a1     	adrp	x1, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  4cfc38: b9437421     	ldr	w1, [x1, #0x374]
  4cfc3c: b9405be0     	ldr	w0, [sp, #0x58]
  4cfc40: 531e7400     	lsl	w0, w0, #2
  4cfc44: 93407c00     	sxtw	x0, w0
  4cfc48: b8606820     	ldr	w0, [x1, x0]
  4cfc4c: 2a0003e1     	mov	w1, w0
  4cfc50: f00066a0     	adrp	x0, 0x11a6000 <NAN+0x3e8>
  4cfc54: 113c8000     	add	w0, w0, #0xf20
  4cfc58: 94285864     	bl	0xee5de8 <va(char*, ...)>
  4cfc5c: b9005fe0     	str	w0, [sp, #0x5c]
  4cfc60: b9405fe1     	ldr	w1, [sp, #0x5c]
  4cfc64: b9401fe0     	ldr	w0, [sp, #0x1c]
  4cfc68: 94002d57     	bl	0x4db1c4 <Scr_SetErrorMessage(int, char*)>
  4cfc6c: d000a1a1     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  4cfc70: b94c0c21     	ldr	w1, [x1, #0xc0c]
  4cfc74: b9401fe2     	ldr	w2, [sp, #0x1c]
  4cfc78: 52885500     	mov	w0, #0x42a8             // =17064
  4cfc7c: 1b007c40     	mul	w0, w2, w0
  4cfc80: 11004000     	add	w0, w0, #0x10
  4cfc84: 93407c00     	sxtw	x0, w0
  4cfc88: 8b000020     	add	x0, x1, x0
  4cfc8c: 3900181f     	strb	wzr, [x0, #0x6]
  4cfc90: b9401fe0     	ldr	w0, [sp, #0x1c]
  4cfc94: 97fff8d7     	bl	0x4cdff0 <Scr_ErrorInternal(int)>
  4cfc98: b9401be0     	ldr	w0, [sp, #0x18]
  4cfc9c: b9400000     	ldr	w0, [x0]
  4cfca0: b9005be0     	str	w0, [sp, #0x58]
  4cfca4: b9405be0     	ldr	w0, [sp, #0x58]
  4cfca8: 71001c1f     	cmp	w0, #0x7
  4cfcac: 54fff6a0     	b.eq	0x4cfb80 <Scr_GetDvar(int, VariableValue*)+0x30>
  4cfcb0: b9405be0     	ldr	w0, [sp, #0x58]
  4cfcb4: 7100141f     	cmp	w0, #0x5
  4cfcb8: 54fff640     	b.eq	0x4cfb80 <Scr_GetDvar(int, VariableValue*)+0x30>
  4cfcbc: b9401be0     	ldr	w0, [sp, #0x18]
  4cfcc0: 11001000     	add	w0, w0, #0x4
  4cfcc4: 2a0003e0     	mov	w0, w0
  4cfcc8: b9400000     	ldr	w0, [x0]
  4cfccc: b9005be0     	str	w0, [sp, #0x58]
  4cfcd0: b9405be0     	ldr	w0, [sp, #0x58]
  4cfcd4: 7100001f     	cmp	w0, #0x0
  4cfcd8: 540002c0     	b.eq	0x4cfd30 <Scr_GetDvar(int, VariableValue*)+0x1e0>
  4cfcdc: 9000a1a0     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  4cfce0: b945d800     	ldr	w0, [x0, #0x5d8]
  4cfce4: b9400002     	ldr	w2, [x0]
  4cfce8: b9405be1     	ldr	w1, [sp, #0x58]
  4cfcec: 2a0103e0     	mov	w0, w1
  4cfcf0: 531f7800     	lsl	w0, w0, #1
  4cfcf4: 0b010000     	add	w0, w0, w1
  4cfcf8: 531d7000     	lsl	w0, w0, #3
  4cfcfc: 11001000     	add	w0, w0, #0x4
  4cfd00: 2a0203e1     	mov	w1, w2
  4cfd04: 0b010000     	add	w0, w0, w1
  4cfd08: b9005fe0     	str	w0, [sp, #0x5c]
  4cfd0c: b9405fe0     	ldr	w0, [sp, #0x5c]
  4cfd10: 7100001f     	cmp	w0, #0x0
  4cfd14: 540000e0     	b.eq	0x4cfd30 <Scr_GetDvar(int, VariableValue*)+0x1e0>
  4cfd18: b9405fe0     	ldr	w0, [sp, #0x5c]
  4cfd1c: 39c00000     	ldrsb	w0, [x0]
  4cfd20: 7100001f     	cmp	w0, #0x0
  4cfd24: 54000060     	b.eq	0x4cfd30 <Scr_GetDvar(int, VariableValue*)+0x1e0>
  4cfd28: 52800020     	mov	w0, #0x1                // =1
  4cfd2c: 14000002     	b	0x4cfd34 <Scr_GetDvar(int, VariableValue*)+0x1e4>
  4cfd30: 52800000     	mov	w0, #0x0                // =0
  4cfd34: 12000000     	and	w0, w0, #0x1
  4cfd38: 7100001f     	cmp	w0, #0x0
  4cfd3c: 540000c0     	b.eq	0x4cfd54 <Scr_GetDvar(int, VariableValue*)+0x204>
  4cfd40: 52800001     	mov	w1, #0x0                // =0
  4cfd44: b9405fe0     	ldr	w0, [sp, #0x5c]
  4cfd48: 940fa3eb     	bl	0x8b8cf4 <Com_HashString(char*, int)>
  4cfd4c: b9005be0     	str	w0, [sp, #0x58]
  4cfd50: 17ffff90     	b	0x4cfb90 <Scr_GetDvar(int, VariableValue*)+0x40>
  4cfd54: f00066a0     	adrp	x0, 0x11a6000 <NAN+0x3e8>
  4cfd58: 113c6000     	add	w0, w0, #0xf18
  4cfd5c: b9005fe0     	str	w0, [sp, #0x5c]
  4cfd60: b9401be1     	ldr	w1, [sp, #0x18]
  4cfd64: b9401fe0     	ldr	w0, [sp, #0x1c]
  4cfd68: 97fb1191     	bl	0x3943ac <RemoveRefToValue(int, VariableValue*)>
  4cfd6c: b9401be0     	ldr	w0, [sp, #0x18]
  4cfd70: 52800041     	mov	w1, #0x2                // =2
  4cfd74: b9000001     	str	w1, [x0]
  4cfd78: b9405fe0     	ldr	w0, [sp, #0x5c]
  4cfd7c: b90057e0     	str	w0, [sp, #0x54]
  4cfd80: b94057e0     	ldr	w0, [sp, #0x54]
  4cfd84: 39400000     	ldrb	w0, [x0]
  4cfd88: 39013fe0     	strb	w0, [sp, #0x4f]
  4cfd8c: b94057e0     	ldr	w0, [sp, #0x54]
  4cfd90: 11000400     	add	w0, w0, #0x1
  4cfd94: b90057e0     	str	w0, [sp, #0x54]
  4cfd98: 39c13fe0     	ldrsb	w0, [sp, #0x4f]
  4cfd9c: 7100001f     	cmp	w0, #0x0
  4cfda0: 54ffff01     	b.ne	0x4cfd80 <Scr_GetDvar(int, VariableValue*)+0x230>
  4cfda4: b9405fe0     	ldr	w0, [sp, #0x5c]
  4cfda8: 4b0003e0     	neg	w0, w0
  4cfdac: 2a0003e1     	mov	w1, w0
  4cfdb0: b94057e0     	ldr	w0, [sp, #0x54]
  4cfdb4: 0b010000     	add	w0, w0, w1
  4cfdb8: 2a0003e0     	mov	w0, w0
  4cfdbc: 2a0003e2     	mov	w2, w0
  4cfdc0: 52800001     	mov	w1, #0x0                // =0
  4cfdc4: b9405fe0     	ldr	w0, [sp, #0x5c]
  4cfdc8: 94110a63     	bl	0x912754 <SL_GetStringOfSize(char*, unsigned int, unsigned int)>
  4cfdcc: b9004be0     	str	w0, [sp, #0x48]
  4cfdd0: b9401be0     	ldr	w0, [sp, #0x18]
  4cfdd4: b9404be1     	ldr	w1, [sp, #0x48]
  4cfdd8: b9000401     	str	w1, [x0, #0x4]
  4cfddc: d503201f     	nop
  4cfde0: a8c67bfd     	ldp	x29, x30, [sp], #0x60
  4cfde4: d65f03c0     	ret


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

009162f8 <FindVariable(int, unsigned int, unsigned int)>:
  9162f8: d100c3ff     	sub	sp, sp, #0x30
  9162fc: b9000fe0     	str	w0, [sp, #0xc]
  916300: b9000be1     	str	w1, [sp, #0x8]
  916304: b90007e2     	str	w2, [sp, #0x4]
  916308: b0007f41     	adrp	x1, 0x18ff000 <_GLOBAL_OFFSET_TABLE_+0x2a98>
  91630c: b946f421     	ldr	w1, [x1, #0x6f4]
  916310: b9400fe0     	ldr	w0, [sp, #0xc]
  916314: 53175800     	lsl	w0, w0, #9
  916318: 11040000     	add	w0, w0, #0x100
  91631c: 93407c00     	sxtw	x0, w0
  916320: b8606820     	ldr	w0, [x1, x0]
  916324: b90027e0     	str	w0, [sp, #0x24]
  916328: b9400be1     	ldr	w1, [sp, #0x8]
  91632c: 52800ca0     	mov	w0, #0x65               // =101
  916330: 1b007c21     	mul	w1, w1, w0
  916334: b94007e0     	ldr	w0, [sp, #0x4]
  916338: 0b000020     	add	w0, w1, w0
  91633c: 12003800     	and	w0, w0, #0x7fff
  916340: 531f7800     	lsl	w0, w0, #1
  916344: b94027e1     	ldr	w1, [sp, #0x24]
  916348: 0b000020     	add	w0, w1, w0
  91634c: 2a0003e0     	mov	w0, w0
  916350: 79400000     	ldrh	w0, [x0]
  916354: 790047e0     	strh	w0, [sp, #0x22]
  916358: 794047e0     	ldrh	w0, [sp, #0x22]
  91635c: 7100001f     	cmp	w0, #0x0
  916360: 54000061     	b.ne	0x91636c <FindVariable(int, unsigned int, unsigned int)+0x74>
  916364: 52800000     	mov	w0, #0x0                // =0
  916368: 1400004c     	b	0x916498 <FindVariable(int, unsigned int, unsigned int)+0x1a0>
  91636c: b9400be0     	ldr	w0, [sp, #0x8]
  916370: 53103c01     	lsl	w1, w0, #16
  916374: b94007e0     	ldr	w0, [sp, #0x4]
  916378: 53087c00     	lsr	w0, w0, #8
  91637c: 2a000020     	orr	w0, w1, w0
  916380: b9001fe0     	str	w0, [sp, #0x1c]
  916384: b0007f41     	adrp	x1, 0x18ff000 <_GLOBAL_OFFSET_TABLE_+0x2a98>
  916388: b946f421     	ldr	w1, [x1, #0x6f4]
  91638c: b9400fe0     	ldr	w0, [sp, #0xc]
  916390: 53175800     	lsl	w0, w0, #9
  916394: 11060000     	add	w0, w0, #0x180
  916398: 93407c00     	sxtw	x0, w0
  91639c: b8606821     	ldr	w1, [x1, x0]
  9163a0: 794047e0     	ldrh	w0, [sp, #0x22]
  9163a4: 531c6c00     	lsl	w0, w0, #4
  9163a8: 0b010000     	add	w0, w0, w1
  9163ac: b9002be0     	str	w0, [sp, #0x28]
  9163b0: b9402be0     	ldr	w0, [sp, #0x28]
  9163b4: b9400800     	ldr	w0, [x0, #0x8]
  9163b8: b9401fe1     	ldr	w1, [sp, #0x1c]
  9163bc: 6b00003f     	cmp	w1, w0
  9163c0: 540006a0     	b.eq	0x916494 <FindVariable(int, unsigned int, unsigned int)+0x19c>
  9163c4: b9402be0     	ldr	w0, [sp, #0x28]
  9163c8: 79400800     	ldrh	w0, [x0, #0x4]
  9163cc: 79005fe0     	strh	w0, [sp, #0x2e]
  9163d0: 79405fe0     	ldrh	w0, [sp, #0x2e]
  9163d4: 7100001f     	cmp	w0, #0x0
  9163d8: 54000061     	b.ne	0x9163e4 <FindVariable(int, unsigned int, unsigned int)+0xec>
  9163dc: 52800000     	mov	w0, #0x0                // =0
  9163e0: 1400002e     	b	0x916498 <FindVariable(int, unsigned int, unsigned int)+0x1a0>
  9163e4: b0007f41     	adrp	x1, 0x18ff000 <_GLOBAL_OFFSET_TABLE_+0x2a98>
  9163e8: b946f421     	ldr	w1, [x1, #0x6f4]
  9163ec: b9400fe0     	ldr	w0, [sp, #0xc]
  9163f0: 53175800     	lsl	w0, w0, #9
  9163f4: 11060000     	add	w0, w0, #0x180
  9163f8: 93407c00     	sxtw	x0, w0
  9163fc: b8606821     	ldr	w1, [x1, x0]
  916400: 79405fe0     	ldrh	w0, [sp, #0x2e]
  916404: 531c6c00     	lsl	w0, w0, #4
  916408: 0b010000     	add	w0, w0, w1
  91640c: b9001be0     	str	w0, [sp, #0x18]
  916410: b9401be0     	ldr	w0, [sp, #0x18]
  916414: b9400800     	ldr	w0, [x0, #0x8]
  916418: b9401fe1     	ldr	w1, [sp, #0x1c]
  91641c: 6b00003f     	cmp	w1, w0
  916420: 540000e0     	b.eq	0x91643c <FindVariable(int, unsigned int, unsigned int)+0x144>
  916424: b9401be0     	ldr	w0, [sp, #0x18]
  916428: 79400800     	ldrh	w0, [x0, #0x4]
  91642c: 79005fe0     	strh	w0, [sp, #0x2e]
  916430: b9401be0     	ldr	w0, [sp, #0x18]
  916434: b9002be0     	str	w0, [sp, #0x28]
  916438: 17ffffe6     	b	0x9163d0 <FindVariable(int, unsigned int, unsigned int)+0xd8>
  91643c: d503201f     	nop
  916440: b9401be0     	ldr	w0, [sp, #0x18]
  916444: 79400801     	ldrh	w1, [x0, #0x4]
  916448: b9402be0     	ldr	w0, [sp, #0x28]
  91644c: 79000801     	strh	w1, [x0, #0x4]
  916450: b9401be0     	ldr	w0, [sp, #0x18]
  916454: 794047e1     	ldrh	w1, [sp, #0x22]
  916458: 79000801     	strh	w1, [x0, #0x4]
  91645c: b9400be1     	ldr	w1, [sp, #0x8]
  916460: 52800ca0     	mov	w0, #0x65               // =101
  916464: 1b007c21     	mul	w1, w1, w0
  916468: b94007e0     	ldr	w0, [sp, #0x4]
  91646c: 0b000020     	add	w0, w1, w0
  916470: 12003800     	and	w0, w0, #0x7fff
  916474: 531f7800     	lsl	w0, w0, #1
  916478: b94027e1     	ldr	w1, [sp, #0x24]
  91647c: 0b000020     	add	w0, w1, w0
  916480: 2a0003e0     	mov	w0, w0
  916484: 79405fe1     	ldrh	w1, [sp, #0x2e]
  916488: 79000001     	strh	w1, [x0]
  91648c: 79405fe0     	ldrh	w0, [sp, #0x2e]
  916490: 14000002     	b	0x916498 <FindVariable(int, unsigned int, unsigned int)+0x1a0>
  916494: 794047e0     	ldrh	w0, [sp, #0x22]
  916498: 9100c3ff     	add	sp, sp, #0x30
  91649c: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

0079a120 <GScr_SetDvar()>:
  79a120: d12103ff     	sub	sp, sp, #0x840
  79a124: a9007bfd     	stp	x29, x30, [sp]
  79a128: 910003fd     	mov	x29, sp
  79a12c: 52800001     	mov	w1, #0x0                // =0
  79a130: 52800000     	mov	w0, #0x0                // =0
  79a134: 94061e61     	bl	0x921ab8 <Scr_GetConstString(int, unsigned int)>
  79a138: b90837e0     	str	w0, [sp, #0x834]
  79a13c: b94837e0     	ldr	w0, [sp, #0x834]
  79a140: 7100001f     	cmp	w0, #0x0
  79a144: 54000061     	b.ne	0x79a150 <GScr_SetDvar()+0x30>
  79a148: b9083bff     	str	wzr, [sp, #0x838]
  79a14c: 1400000d     	b	0x79a180 <GScr_SetDvar()+0x60>
  79a150: b0008b40     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  79a154: b945d800     	ldr	w0, [x0, #0x5d8]
  79a158: b9400002     	ldr	w2, [x0]
  79a15c: b94837e1     	ldr	w1, [sp, #0x834]
  79a160: 2a0103e0     	mov	w0, w1
  79a164: 531f7800     	lsl	w0, w0, #1
  79a168: 0b010000     	add	w0, w0, w1
  79a16c: 531d7000     	lsl	w0, w0, #3
  79a170: 11001000     	add	w0, w0, #0x4
  79a174: 2a0203e1     	mov	w1, w2
  79a178: 0b010000     	add	w0, w0, w1
  79a17c: b9083be0     	str	w0, [sp, #0x838]
  79a180: b9483be0     	ldr	w0, [sp, #0x838]
  79a184: 940833a8     	bl	0x9a7024 <Dvar_IsValidName(char*)>
  79a188: 3920cfe0     	strb	w0, [sp, #0x833]
  79a18c: 3960cfe0     	ldrb	w0, [sp, #0x833]
  79a190: 52000000     	eor	w0, w0, #0x1
  79a194: 12001c00     	and	w0, w0, #0xff
  79a198: 12000000     	and	w0, w0, #0x1
  79a19c: 7100001f     	cmp	w0, #0x0
  79a1a0: 540001c0     	b.eq	0x79a1d8 <GScr_SetDvar()+0xb8>
  79a1a4: b9483be1     	ldr	w1, [sp, #0x838]
  79a1a8: b0005140     	adrp	x0, 0x11c3000 <NAN+0x460>
  79a1ac: 11356000     	add	w0, w0, #0xd58
  79a1b0: 941d2f0e     	bl	0xee5de8 <va(char*, ...)>
  79a1b4: b9083fe0     	str	w0, [sp, #0x83c]
  79a1b8: b9483fe1     	ldr	w1, [sp, #0x83c]
  79a1bc: 52800000     	mov	w0, #0x0                // =0
  79a1c0: 97f50401     	bl	0x4db1c4 <Scr_SetErrorMessage(int, char*)>
  79a1c4: f0008b40     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  79a1c8: b94c0c00     	ldr	w0, [x0, #0xc0c]
  79a1cc: 3900581f     	strb	wzr, [x0, #0x16]
  79a1d0: 52800000     	mov	w0, #0x0                // =0
  79a1d4: 97f4cf87     	bl	0x4cdff0 <Scr_ErrorInternal(int)>
  79a1d8: f0008b40     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  79a1dc: b94c0c00     	ldr	w0, [x0, #0xc0c]
  79a1e0: b9401c00     	ldr	w0, [x0, #0x1c]
  79a1e4: 7100041f     	cmp	w0, #0x1
  79a1e8: 540004c8     	b.hi	0x79a280 <GScr_SetDvar()+0x160>
  79a1ec: 52800041     	mov	w1, #0x2                // =2
  79a1f0: b0005140     	adrp	x0, 0x11c3000 <NAN+0x460>
  79a1f4: 11360000     	add	w0, w0, #0xd80
  79a1f8: 941d2efc     	bl	0xee5de8 <va(char*, ...)>
  79a1fc: b9083fe0     	str	w0, [sp, #0x83c]
  79a200: b9483fe1     	ldr	w1, [sp, #0x83c]
  79a204: 52800000     	mov	w0, #0x0                // =0
  79a208: 97f503ef     	bl	0x4db1c4 <Scr_SetErrorMessage(int, char*)>
  79a20c: f0008b40     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  79a210: b94c0c00     	ldr	w0, [x0, #0xc0c]
  79a214: 3900581f     	strb	wzr, [x0, #0x16]
  79a218: 52800000     	mov	w0, #0x0                // =0
  79a21c: 97f4cf75     	bl	0x4cdff0 <Scr_ErrorInternal(int)>
  79a220: 14000002     	b	0x79a228 <GScr_SetDvar()+0x108>
  79a224: d503201f     	nop
  79a228: 52800021     	mov	w1, #0x1                // =1
  79a22c: 52800000     	mov	w0, #0x0                // =0
  79a230: 94061e22     	bl	0x921ab8 <Scr_GetConstString(int, unsigned int)>
  79a234: b90837e0     	str	w0, [sp, #0x834]
  79a238: b94837e0     	ldr	w0, [sp, #0x834]
  79a23c: 7100001f     	cmp	w0, #0x0
  79a240: 54000061     	b.ne	0x79a24c <GScr_SetDvar()+0x12c>
  79a244: b9083fff     	str	wzr, [sp, #0x83c]
  79a248: 14000024     	b	0x79a2d8 <GScr_SetDvar()+0x1b8>
  79a24c: b0008b40     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  79a250: b945d800     	ldr	w0, [x0, #0x5d8]
  79a254: b9400002     	ldr	w2, [x0]
  79a258: b94837e1     	ldr	w1, [sp, #0x834]
  79a25c: 2a0103e0     	mov	w0, w1
  79a260: 531f7800     	lsl	w0, w0, #1
  79a264: 0b010000     	add	w0, w0, w1
  79a268: 531d7000     	lsl	w0, w0, #3
  79a26c: 11001000     	add	w0, w0, #0x4
  79a270: 2a0203e1     	mov	w1, w2
  79a274: 0b010000     	add	w0, w0, w1
  79a278: b9083fe0     	str	w0, [sp, #0x83c]
  79a27c: 14000017     	b	0x79a2d8 <GScr_SetDvar()+0x1b8>
  79a280: f0008b40     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  79a284: b94c0c00     	ldr	w0, [x0, #0xc0c]
  79a288: b9401000     	ldr	w0, [x0, #0x10]
  79a28c: 51002000     	sub	w0, w0, #0x8
  79a290: 2a0003e0     	mov	w0, w0
  79a294: b9400000     	ldr	w0, [x0]
  79a298: 71000c1f     	cmp	w0, #0x3
  79a29c: 54fffc41     	b.ne	0x79a224 <GScr_SetDvar()+0x104>
  79a2a0: f0008b40     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  79a2a4: b94c0c00     	ldr	w0, [x0, #0xc0c]
  79a2a8: b9401c00     	ldr	w0, [x0, #0x1c]
  79a2ac: 51000400     	sub	w0, w0, #0x1
  79a2b0: 2a0003e1     	mov	w1, w0
  79a2b4: 911083e0     	add	x0, sp, #0x420
  79a2b8: 52808004     	mov	w4, #0x400              // =1024
  79a2bc: 2a0003e3     	mov	w3, w0
  79a2c0: b0005140     	adrp	x0, 0x11c3000 <NAN+0x460>
  79a2c4: 11368002     	add	w2, w0, #0xda0
  79a2c8: 52800020     	mov	w0, #0x1                // =1
  79a2cc: 940b3a24     	bl	0xa68b5c <Scr_ConstructMessageString(int, int, char*, char*, unsigned int)>
  79a2d0: 911083e0     	add	x0, sp, #0x420
  79a2d4: b9083fe0     	str	w0, [sp, #0x83c]
  79a2d8: 910063e0     	add	x0, sp, #0x18
  79a2dc: 2a0003e1     	mov	w1, w0
  79a2e0: b9483fe0     	ldr	w0, [sp, #0x83c]
  79a2e4: 97fa95ce     	bl	0x63fa1c <CleanDvarValue(char*, char*)>
  79a2e8: b9483be0     	ldr	w0, [sp, #0x838]
  79a2ec: 7100001f     	cmp	w0, #0x0
  79a2f0: 54000280     	b.eq	0x79a340 <GScr_SetDvar()+0x220>
  79a2f4: b9483be0     	ldr	w0, [sp, #0x838]
  79a2f8: 39c00000     	ldrsb	w0, [x0]
  79a2fc: 7100001f     	cmp	w0, #0x0
  79a300: 54000200     	b.eq	0x79a340 <GScr_SetDvar()+0x220>
  79a304: 52800001     	mov	w1, #0x0                // =0
  79a308: b9483be0     	ldr	w0, [sp, #0x838]
  79a30c: 94047a7a     	bl	0x8b8cf4 <Com_HashString(char*, int)>
  79a310: b9082fe0     	str	w0, [sp, #0x82c]
  79a314: b9482fe0     	ldr	w0, [sp, #0x82c]
  79a318: 97fd4fc6     	bl	0x6ee230 <Dvar_FindMalleableVar(int)>
  79a31c: b9082be0     	str	w0, [sp, #0x828]
  79a320: b9482be0     	ldr	w0, [sp, #0x828]
  79a324: 7100001f     	cmp	w0, #0x0
  79a328: 540000c0     	b.eq	0x79a340 <GScr_SetDvar()+0x220>
  79a32c: 52800002     	mov	w2, #0x0                // =0
  79a330: b9483fe1     	ldr	w1, [sp, #0x83c]
  79a334: b9482be0     	ldr	w0, [sp, #0x828]
  79a338: 94083615     	bl	0x9a7b8c <Dvar_SetFromStringFromSource(dvar_t*, char*, int)>
  79a33c: 14000007     	b	0x79a358 <GScr_SetDvar()+0x238>
  79a340: b0005140     	adrp	x0, 0x11c3000 <NAN+0x460>
  79a344: 1136c003     	add	w3, w0, #0xdb0
  79a348: 52880002     	mov	w2, #0x4000             // =16384
  79a34c: b9483fe1     	ldr	w1, [sp, #0x83c]
  79a350: b9483be0     	ldr	w0, [sp, #0x838]
  79a354: 94082ba1     	bl	0x9a51d8 <_Dvar_RegisterString(char*, char*, unsigned int, char*)>
  79a358: b9483be0     	ldr	w0, [sp, #0x838]
  79a35c: 7100001f     	cmp	w0, #0x0
  79a360: 54000240     	b.eq	0x79a3a8 <GScr_SetDvar()+0x288>
  79a364: b9483be0     	ldr	w0, [sp, #0x838]
  79a368: 39c00000     	ldrsb	w0, [x0]
  79a36c: 7100001f     	cmp	w0, #0x0
  79a370: 540001c0     	b.eq	0x79a3a8 <GScr_SetDvar()+0x288>
  79a374: 52800001     	mov	w1, #0x0                // =0
  79a378: b9483be0     	ldr	w0, [sp, #0x838]
  79a37c: 94047a5e     	bl	0x8b8cf4 <Com_HashString(char*, int)>
  79a380: b9082fe0     	str	w0, [sp, #0x82c]
  79a384: b9482fe0     	ldr	w0, [sp, #0x82c]
  79a388: 97fd4faa     	bl	0x6ee230 <Dvar_FindMalleableVar(int)>
  79a38c: b9082be0     	str	w0, [sp, #0x828]
  79a390: b9482be0     	ldr	w0, [sp, #0x828]
  79a394: b9400c00     	ldr	w0, [x0, #0xc]
  79a398: 32160001     	orr	w1, w0, #0x400
  79a39c: b9482be0     	ldr	w0, [sp, #0x828]
  79a3a0: b9000c01     	str	w1, [x0, #0xc]
  79a3a4: 14000005     	b	0x79a3b8 <GScr_SetDvar()+0x298>
  79a3a8: b94827e0     	ldr	w0, [sp, #0x824]
  79a3ac: 32160000     	orr	w0, w0, #0x400
  79a3b0: b90827e0     	str	w0, [sp, #0x824]
  79a3b4: d503201f     	nop
  79a3b8: a9407bfd     	ldp	x29, x30, [sp]
  79a3bc: 912103ff     	add	sp, sp, #0x840
  79a3c0: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

004da3b8 <Scr_ReadFile(int, char*)>:
  4da3b8: a9bd7bfd     	stp	x29, x30, [sp, #-0x30]!
  4da3bc: 910003fd     	mov	x29, sp
  4da3c0: b9001fe0     	str	w0, [sp, #0x1c]
  4da3c4: b9001be1     	str	w1, [sp, #0x18]
  4da3c8: f000a140     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  4da3cc: b94f5c00     	ldr	w0, [x0, #0xf5c]
  4da3d0: b9400000     	ldr	w0, [x0]
  4da3d4: f100001f     	cmp	x0, #0x0
  4da3d8: 54000940     	b.eq	0x4da500 <Scr_ReadFile(int, char*)+0x148>
  4da3dc: f000a140     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  4da3e0: b94f5c00     	ldr	w0, [x0, #0xf5c]
  4da3e4: b9400000     	ldr	w0, [x0]
  4da3e8: b9401000     	ldr	w0, [x0, #0x10]
  4da3ec: 71001c1f     	cmp	w0, #0x7
  4da3f0: 54000321     	b.ne	0x4da454 <Scr_ReadFile(int, char*)+0x9c>
  4da3f4: f000a140     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  4da3f8: b94f5c00     	ldr	w0, [x0, #0xf5c]
  4da3fc: b9400000     	ldr	w0, [x0]
  4da400: b9404800     	ldr	w0, [x0, #0x48]
  4da404: 7100001f     	cmp	w0, #0x0
  4da408: 540000a1     	b.ne	0x4da41c <Scr_ReadFile(int, char*)+0x64>
  4da40c: b0006660     	adrp	x0, 0x11a7000 <NAN+0x238>
  4da410: 11298000     	add	w0, w0, #0xa60
  4da414: b9002fe0     	str	w0, [sp, #0x2c]
  4da418: 14000014     	b	0x4da468 <Scr_ReadFile(int, char*)+0xb0>
  4da41c: f000a140     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  4da420: b94f5c00     	ldr	w0, [x0, #0xf5c]
  4da424: b9400000     	ldr	w0, [x0]
  4da428: b9404c01     	ldr	w1, [x0, #0x4c]
  4da42c: f000a140     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  4da430: b94f5c00     	ldr	w0, [x0, #0xf5c]
  4da434: b9400000     	ldr	w0, [x0]
  4da438: b9401800     	ldr	w0, [x0, #0x18]
  4da43c: 531e7400     	lsl	w0, w0, #2
  4da440: 0b010000     	add	w0, w0, w1
  4da444: 2a0003e0     	mov	w0, w0
  4da448: b9400000     	ldr	w0, [x0]
  4da44c: b9002fe0     	str	w0, [sp, #0x2c]
  4da450: 14000006     	b	0x4da468 <Scr_ReadFile(int, char*)+0xb0>
  4da454: f000a140     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  4da458: b94f5c00     	ldr	w0, [x0, #0xf5c]
  4da45c: b9400000     	ldr	w0, [x0]
  4da460: b9401800     	ldr	w0, [x0, #0x18]
  4da464: b9002fe0     	str	w0, [sp, #0x2c]
  4da468: b9402fe0     	ldr	w0, [sp, #0x2c]
  4da46c: 39c00000     	ldrsb	w0, [x0]
  4da470: 7100001f     	cmp	w0, #0x0
  4da474: 54000460     	b.eq	0x4da500 <Scr_ReadFile(int, char*)+0x148>
  4da478: b000a160     	adrp	x0, 0x1907000 <_GLOBAL_OFFSET_TABLE_+0xaa98>
  4da47c: b9480800     	ldr	w0, [x0, #0x808]
  4da480: 52800021     	mov	w1, #0x1                // =1
  4da484: b9000001     	str	w1, [x0]
  4da488: 9408e528     	bl	0x713928 <FS_GetCurrentThread()>
  4da48c: b9002be0     	str	w0, [sp, #0x28]
  4da490: b9402be0     	ldr	w0, [sp, #0x28]
  4da494: 7100181f     	cmp	w0, #0x6
  4da498: 540000c1     	b.ne	0x4da4b0 <Scr_ReadFile(int, char*)+0xf8>
  4da49c: b0006660     	adrp	x0, 0x11a7000 <NAN+0x238>
  4da4a0: 112f4001     	add	w1, w0, #0xbd0
  4da4a4: 52800020     	mov	w0, #0x1                // =1
  4da4a8: 9410778f     	bl	0x8f82e4 <Com_PrintError(int, char*, ...)>
  4da4ac: 14000015     	b	0x4da500 <Scr_ReadFile(int, char*)+0x148>
  4da4b0: 910083e0     	add	x0, sp, #0x20
  4da4b4: b9402be2     	ldr	w2, [sp, #0x28]
  4da4b8: 2a0003e1     	mov	w1, w0
  4da4bc: b9401be0     	ldr	w0, [sp, #0x18]
  4da4c0: 9408e08f     	bl	0x7126fc <FS_FOpenFileReadForThread(char*, int*, int)>
  4da4c4: b90027e0     	str	w0, [sp, #0x24]
  4da4c8: b94027e0     	ldr	w0, [sp, #0x24]
  4da4cc: 7100001f     	cmp	w0, #0x0
  4da4d0: 5400018b     	b.lt	0x4da500 <Scr_ReadFile(int, char*)+0x148>
  4da4d4: b94023e0     	ldr	w0, [sp, #0x20]
  4da4d8: 941011e2     	bl	0x8dec60 <FS_FCloseFile(int)>
  4da4dc: 52800024     	mov	w4, #0x1                // =1
  4da4e0: 52800003     	mov	w3, #0x0                // =0
  4da4e4: b9401be2     	ldr	w2, [sp, #0x18]
  4da4e8: 52800001     	mov	w1, #0x0                // =0
  4da4ec: b9401fe0     	ldr	w0, [sp, #0x1c]
  4da4f0: 9400004f     	bl	0x4da62c <Scr_ReadFile_LoadObj(int, char*, char*, unsigned char*, bool)>
  4da4f4: b9002fe0     	str	w0, [sp, #0x2c]
  4da4f8: b9402fe0     	ldr	w0, [sp, #0x2c]
  4da4fc: 14000009     	b	0x4da520 <Scr_ReadFile(int, char*)+0x168>
  4da500: 52800024     	mov	w4, #0x1                // =1
  4da504: 52800003     	mov	w3, #0x0                // =0
  4da508: b9401be2     	ldr	w2, [sp, #0x18]
  4da50c: 52800001     	mov	w1, #0x0                // =0
  4da510: b9401fe0     	ldr	w0, [sp, #0x1c]
  4da514: 94000005     	bl	0x4da528 <Scr_ReadFile_FastFile(int, char*, char*, unsigned char*, bool)>
  4da518: b9002fe0     	str	w0, [sp, #0x2c]
  4da51c: b9402fe0     	ldr	w0, [sp, #0x2c]
  4da520: a8c37bfd     	ldp	x29, x30, [sp], #0x30
  4da524: d65f03c0     	ret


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

00a69ea0 <Scr_GetMethod(char**, int*, int*, int*)>:
  a69ea0: a9bd7bfd     	stp	x29, x30, [sp, #-0x30]!
  a69ea4: 910003fd     	mov	x29, sp
  a69ea8: b9001fe0     	str	w0, [sp, #0x1c]
  a69eac: b9001be1     	str	w1, [sp, #0x18]
  a69eb0: b90017e2     	str	w2, [sp, #0x14]
  a69eb4: b90013e3     	str	w3, [sp, #0x10]
  a69eb8: b9401be0     	ldr	w0, [sp, #0x18]
  a69ebc: b900001f     	str	wzr, [x0]
  a69ec0: b94013e2     	ldr	w2, [sp, #0x10]
  a69ec4: b94017e1     	ldr	w1, [sp, #0x14]
  a69ec8: b9401fe0     	ldr	w0, [sp, #0x1c]
  a69ecc: 97fea893     	bl	0xa14118 <Player_GetMethod(char**, int*, int*)>
  a69ed0: b9002fe0     	str	w0, [sp, #0x2c]
  a69ed4: b9402fe0     	ldr	w0, [sp, #0x2c]
  a69ed8: 7100001f     	cmp	w0, #0x0
  a69edc: 54000841     	b.ne	0xa69fe4 <Scr_GetMethod(char**, int*, int*, int*)+0x144>
  a69ee0: b94013e2     	ldr	w2, [sp, #0x10]
  a69ee4: b94017e1     	ldr	w1, [sp, #0x14]
  a69ee8: b9401fe0     	ldr	w0, [sp, #0x1c]
  a69eec: 94000e9f     	bl	0xa6d968 <ScriptEnt_GetMethod(char**, int*, int*)>
  a69ef0: b9002fe0     	str	w0, [sp, #0x2c]
  a69ef4: b9402fe0     	ldr	w0, [sp, #0x2c]
  a69ef8: 7100001f     	cmp	w0, #0x0
  a69efc: 54000741     	b.ne	0xa69fe4 <Scr_GetMethod(char**, int*, int*, int*)+0x144>
  a69f00: b94013e2     	ldr	w2, [sp, #0x10]
  a69f04: b94017e1     	ldr	w1, [sp, #0x14]
  a69f08: b9401fe0     	ldr	w0, [sp, #0x1c]
  a69f0c: 94015fc1     	bl	0xac1e10 <ScriptVehicle_GetMethod(char**, int*, int*)>
  a69f10: b9002fe0     	str	w0, [sp, #0x2c]
  a69f14: b9402fe0     	ldr	w0, [sp, #0x2c]
  a69f18: 7100001f     	cmp	w0, #0x0
  a69f1c: 54000641     	b.ne	0xa69fe4 <Scr_GetMethod(char**, int*, int*, int*)+0x144>
  a69f20: b94013e2     	ldr	w2, [sp, #0x10]
  a69f24: b94017e1     	ldr	w1, [sp, #0x14]
  a69f28: b9401fe0     	ldr	w0, [sp, #0x1c]
  a69f2c: 97ff0598     	bl	0xa2b58c <HudElem_GetMethod(char**, int*, int*)>
  a69f30: b9002fe0     	str	w0, [sp, #0x2c]
  a69f34: b9402fe0     	ldr	w0, [sp, #0x2c]
  a69f38: 7100001f     	cmp	w0, #0x0
  a69f3c: 54000541     	b.ne	0xa69fe4 <Scr_GetMethod(char**, int*, int*, int*)+0x144>
  a69f40: b94013e2     	ldr	w2, [sp, #0x10]
  a69f44: b94017e1     	ldr	w1, [sp, #0x14]
  a69f48: b9401fe0     	ldr	w0, [sp, #0x1c]
  a69f4c: 97ffbf8c     	bl	0xa59d7c <Helicopter_GetMethod(char**, int*, int*)>
  a69f50: b9002fe0     	str	w0, [sp, #0x2c]
  a69f54: b9402fe0     	ldr	w0, [sp, #0x2c]
  a69f58: 7100001f     	cmp	w0, #0x0
  a69f5c: 54000441     	b.ne	0xa69fe4 <Scr_GetMethod(char**, int*, int*, int*)+0x144>
  a69f60: b94013e2     	ldr	w2, [sp, #0x10]
  a69f64: b94017e1     	ldr	w1, [sp, #0x14]
  a69f68: b9401fe0     	ldr	w0, [sp, #0x1c]
  a69f6c: 97ddc4da     	bl	0x1db2d4 <Actor_GetMethod(char**, int*, int*)>
  a69f70: b9002fe0     	str	w0, [sp, #0x2c]
  a69f74: b9402fe0     	ldr	w0, [sp, #0x2c]
  a69f78: 7100001f     	cmp	w0, #0x0
  a69f7c: 54000341     	b.ne	0xa69fe4 <Scr_GetMethod(char**, int*, int*, int*)+0x144>
  a69f80: b94013e3     	ldr	w3, [sp, #0x10]
  a69f84: b94017e2     	ldr	w2, [sp, #0x14]
  a69f88: b9401be1     	ldr	w1, [sp, #0x18]
  a69f8c: b9401fe0     	ldr	w0, [sp, #0x1c]
  a69f90: 97ffc094     	bl	0xa5a1e0 <BuiltIn_GetCommonMethod(char**, int*, int*, int*)>
  a69f94: b9002fe0     	str	w0, [sp, #0x2c]
  a69f98: b9402fe0     	ldr	w0, [sp, #0x2c]
  a69f9c: 7100001f     	cmp	w0, #0x0
  a69fa0: 540000e1     	b.ne	0xa69fbc <Scr_GetMethod(char**, int*, int*, int*)+0x11c>
  a69fa4: b94013e3     	ldr	w3, [sp, #0x10]
  a69fa8: b94017e2     	ldr	w2, [sp, #0x14]
  a69fac: b9401be1     	ldr	w1, [sp, #0x18]
  a69fb0: b9401fe0     	ldr	w0, [sp, #0x1c]
  a69fb4: 97ed32c7     	bl	0x5b6ad0 <BuiltIn_GetMethod(char**, int*, int*, int*)>
  a69fb8: b9002fe0     	str	w0, [sp, #0x2c]
  a69fbc: b9402fe0     	ldr	w0, [sp, #0x2c]
  a69fc0: 7100001f     	cmp	w0, #0x0
  a69fc4: 54000101     	b.ne	0xa69fe4 <Scr_GetMethod(char**, int*, int*, int*)+0x144>
  a69fc8: b94013e4     	ldr	w4, [sp, #0x10]
  a69fcc: b94017e3     	ldr	w3, [sp, #0x14]
  a69fd0: b9401be2     	ldr	w2, [sp, #0x18]
  a69fd4: b9401fe1     	ldr	w1, [sp, #0x1c]
  a69fd8: 52800000     	mov	w0, #0x0                // =0
  a69fdc: 97fa87a4     	bl	0x90be6c <Scr_PlutoGetMethod_NotRetail(int, char**, int*, int*, int*)>
  a69fe0: b9002fe0     	str	w0, [sp, #0x2c]
  a69fe4: b9402fe0     	ldr	w0, [sp, #0x2c]
  a69fe8: a8c37bfd     	ldp	x29, x30, [sp], #0x30
  a69fec: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

004d0b7c <Scr_GetDvarInt(int, VariableValue*)>:
  4d0b7c: a9bb7bfd     	stp	x29, x30, [sp, #-0x50]!
  4d0b80: 910003fd     	mov	x29, sp
  4d0b84: f9000bf3     	str	x19, [sp, #0x10]
  4d0b88: b9002fe0     	str	w0, [sp, #0x2c]
  4d0b8c: b9002be1     	str	w1, [sp, #0x28]
  4d0b90: b9402be0     	ldr	w0, [sp, #0x28]
  4d0b94: b9400000     	ldr	w0, [x0]
  4d0b98: b9004be0     	str	w0, [sp, #0x48]
  4d0b9c: b9404be0     	ldr	w0, [sp, #0x48]
  4d0ba0: 71001c1f     	cmp	w0, #0x7
  4d0ba4: 540009e0     	b.eq	0x4d0ce0 <Scr_GetDvarInt(int, VariableValue*)+0x164>
  4d0ba8: b9404be0     	ldr	w0, [sp, #0x48]
  4d0bac: 7100141f     	cmp	w0, #0x5
  4d0bb0: 540003a0     	b.eq	0x4d0c24 <Scr_GetDvarInt(int, VariableValue*)+0xa8>
  4d0bb4: b9404be0     	ldr	w0, [sp, #0x48]
  4d0bb8: 7100081f     	cmp	w0, #0x2
  4d0bbc: 54000340     	b.eq	0x4d0c24 <Scr_GetDvarInt(int, VariableValue*)+0xa8>
  4d0bc0: f000a181     	adrp	x1, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  4d0bc4: b9437421     	ldr	w1, [x1, #0x374]
  4d0bc8: b9404be0     	ldr	w0, [sp, #0x48]
  4d0bcc: 531e7400     	lsl	w0, w0, #2
  4d0bd0: 93407c00     	sxtw	x0, w0
  4d0bd4: b8606820     	ldr	w0, [x1, x0]
  4d0bd8: 2a0003e1     	mov	w1, w0
  4d0bdc: d00066a0     	adrp	x0, 0x11a6000 <NAN+0x3e8>
  4d0be0: 113c8000     	add	w0, w0, #0xf20
  4d0be4: 94285481     	bl	0xee5de8 <va(char*, ...)>
  4d0be8: b9004fe0     	str	w0, [sp, #0x4c]
  4d0bec: b9404fe1     	ldr	w1, [sp, #0x4c]
  4d0bf0: b9402fe0     	ldr	w0, [sp, #0x2c]
  4d0bf4: 94002974     	bl	0x4db1c4 <Scr_SetErrorMessage(int, char*)>
  4d0bf8: b000a1a1     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  4d0bfc: b94c0c21     	ldr	w1, [x1, #0xc0c]
  4d0c00: b9402fe2     	ldr	w2, [sp, #0x2c]
  4d0c04: 52885500     	mov	w0, #0x42a8             // =17064
  4d0c08: 1b007c40     	mul	w0, w2, w0
  4d0c0c: 11004000     	add	w0, w0, #0x10
  4d0c10: 93407c00     	sxtw	x0, w0
  4d0c14: 8b000020     	add	x0, x1, x0
  4d0c18: 3900181f     	strb	wzr, [x0, #0x6]
  4d0c1c: b9402fe0     	ldr	w0, [sp, #0x2c]
  4d0c20: 97fff4f4     	bl	0x4cdff0 <Scr_ErrorInternal(int)>
  4d0c24: b9402be0     	ldr	w0, [sp, #0x28]
  4d0c28: b9400000     	ldr	w0, [x0]
  4d0c2c: b9004be0     	str	w0, [sp, #0x48]
  4d0c30: b9404be0     	ldr	w0, [sp, #0x48]
  4d0c34: 71001c1f     	cmp	w0, #0x7
  4d0c38: 54000540     	b.eq	0x4d0ce0 <Scr_GetDvarInt(int, VariableValue*)+0x164>
  4d0c3c: b9404be0     	ldr	w0, [sp, #0x48]
  4d0c40: 7100141f     	cmp	w0, #0x5
  4d0c44: 540004e0     	b.eq	0x4d0ce0 <Scr_GetDvarInt(int, VariableValue*)+0x164>
  4d0c48: b9402be0     	ldr	w0, [sp, #0x28]
  4d0c4c: 11001000     	add	w0, w0, #0x4
  4d0c50: 2a0003e0     	mov	w0, w0
  4d0c54: b9400000     	ldr	w0, [x0]
  4d0c58: b9004be0     	str	w0, [sp, #0x48]
  4d0c5c: b9404be0     	ldr	w0, [sp, #0x48]
  4d0c60: 7100001f     	cmp	w0, #0x0
  4d0c64: 54000061     	b.ne	0x4d0c70 <Scr_GetDvarInt(int, VariableValue*)+0xf4>
  4d0c68: b9004fff     	str	wzr, [sp, #0x4c]
  4d0c6c: 1400000d     	b	0x4d0ca0 <Scr_GetDvarInt(int, VariableValue*)+0x124>
  4d0c70: f000a180     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  4d0c74: b945d800     	ldr	w0, [x0, #0x5d8]
  4d0c78: b9400002     	ldr	w2, [x0]
  4d0c7c: b9404be1     	ldr	w1, [sp, #0x48]
  4d0c80: 2a0103e0     	mov	w0, w1
  4d0c84: 531f7800     	lsl	w0, w0, #1
  4d0c88: 0b010000     	add	w0, w0, w1
  4d0c8c: 531d7000     	lsl	w0, w0, #3
  4d0c90: 11001000     	add	w0, w0, #0x4
  4d0c94: 2a0203e1     	mov	w1, w2
  4d0c98: 0b010000     	add	w0, w0, w1
  4d0c9c: b9004fe0     	str	w0, [sp, #0x4c]
  4d0ca0: b9404fe0     	ldr	w0, [sp, #0x4c]
  4d0ca4: 942a68ef     	bl	0xf6b060 <SV_Archived_Dvar_GetVariantString(char*)>
  4d0ca8: b9004fe0     	str	w0, [sp, #0x4c]
  4d0cac: b9404fe0     	ldr	w0, [sp, #0x4c]
  4d0cb0: 941c59f7     	bl	0xbe748c <atoi(char*)>
  4d0cb4: b9004be0     	str	w0, [sp, #0x48]
  4d0cb8: b9402be1     	ldr	w1, [sp, #0x28]
  4d0cbc: b9402fe0     	ldr	w0, [sp, #0x2c]
  4d0cc0: 97fb0dbb     	bl	0x3943ac <RemoveRefToValue(int, VariableValue*)>
  4d0cc4: b9402be0     	ldr	w0, [sp, #0x28]
  4d0cc8: b9404be1     	ldr	w1, [sp, #0x48]
  4d0ccc: b9000401     	str	w1, [x0, #0x4]
  4d0cd0: b9402be0     	ldr	w0, [sp, #0x28]
  4d0cd4: 528000e1     	mov	w1, #0x7                // =7
  4d0cd8: b9000001     	str	w1, [x0]
  4d0cdc: 14000047     	b	0x4d0df8 <Scr_GetDvarInt(int, VariableValue*)+0x27c>
  4d0ce0: b9402be0     	ldr	w0, [sp, #0x28]
  4d0ce4: b9400400     	ldr	w0, [x0, #0x4]
  4d0ce8: 94087552     	bl	0x6ee230 <Dvar_FindMalleableVar(int)>
  4d0cec: b90047e0     	str	w0, [sp, #0x44]
  4d0cf0: b94047e0     	ldr	w0, [sp, #0x44]
  4d0cf4: 7100001f     	cmp	w0, #0x0
  4d0cf8: 540000e1     	b.ne	0x4d0d14 <Scr_GetDvarInt(int, VariableValue*)+0x198>
  4d0cfc: b9402be0     	ldr	w0, [sp, #0x28]
  4d0d00: b900041f     	str	wzr, [x0, #0x4]
  4d0d04: b9402be0     	ldr	w0, [sp, #0x28]
  4d0d08: 528000e1     	mov	w1, #0x7                // =7
  4d0d0c: b9000001     	str	w1, [x0]
  4d0d10: 1400003a     	b	0x4d0df8 <Scr_GetDvarInt(int, VariableValue*)+0x27c>
  4d0d14: b94047e0     	ldr	w0, [sp, #0x44]
  4d0d18: b9401000     	ldr	w0, [x0, #0x10]
  4d0d1c: b90043e0     	str	w0, [sp, #0x40]
  4d0d20: b94043e0     	ldr	w0, [sp, #0x40]
  4d0d24: 7100181f     	cmp	w0, #0x6
  4d0d28: 54000540     	b.eq	0x4d0dd0 <Scr_GetDvarInt(int, VariableValue*)+0x254>
  4d0d2c: b94043e0     	ldr	w0, [sp, #0x40]
  4d0d30: 71001c1f     	cmp	w0, #0x7
  4d0d34: 540004e0     	b.eq	0x4d0dd0 <Scr_GetDvarInt(int, VariableValue*)+0x254>
  4d0d38: b94043e0     	ldr	w0, [sp, #0x40]
  4d0d3c: 7100041f     	cmp	w0, #0x1
  4d0d40: 540001a1     	b.ne	0x4d0d74 <Scr_GetDvarInt(int, VariableValue*)+0x1f8>
  4d0d44: b94047e0     	ldr	w0, [sp, #0x44]
  4d0d48: 39406000     	ldrb	w0, [x0, #0x18]
  4d0d4c: 3900ffe0     	strb	w0, [sp, #0x3f]
  4d0d50: b9402be0     	ldr	w0, [sp, #0x28]
  4d0d54: 528000e1     	mov	w1, #0x7                // =7
  4d0d58: b9000001     	str	w1, [x0]
  4d0d5c: b9402be0     	ldr	w0, [sp, #0x28]
  4d0d60: 11001000     	add	w0, w0, #0x4
  4d0d64: 2a0003e0     	mov	w0, w0
  4d0d68: 3940ffe1     	ldrb	w1, [sp, #0x3f]
  4d0d6c: b9000001     	str	w1, [x0]
  4d0d70: 14000022     	b	0x4d0df8 <Scr_GetDvarInt(int, VariableValue*)+0x27c>
  4d0d74: b94043e0     	ldr	w0, [sp, #0x40]
  4d0d78: 7100081f     	cmp	w0, #0x2
  4d0d7c: 54000141     	b.ne	0x4d0da4 <Scr_GetDvarInt(int, VariableValue*)+0x228>
  4d0d80: b94047e0     	ldr	w0, [sp, #0x44]
  4d0d84: bd40181f     	ldr	s31, [x0, #0x18]
  4d0d88: 5ea1bbff     	fcvtzs	s31, s31
  4d0d8c: b9402be0     	ldr	w0, [sp, #0x28]
  4d0d90: bd00041f     	str	s31, [x0, #0x4]
  4d0d94: b9402be0     	ldr	w0, [sp, #0x28]
  4d0d98: 528000e1     	mov	w1, #0x7                // =7
  4d0d9c: b9000001     	str	w1, [x0]
  4d0da0: 14000016     	b	0x4d0df8 <Scr_GetDvarInt(int, VariableValue*)+0x27c>
  4d0da4: b94047e0     	ldr	w0, [sp, #0x44]
  4d0da8: b9401800     	ldr	w0, [x0, #0x18]
  4d0dac: 941c59b8     	bl	0xbe748c <atoi(char*)>
  4d0db0: b9004be0     	str	w0, [sp, #0x48]
  4d0db4: b9402be0     	ldr	w0, [sp, #0x28]
  4d0db8: b9404be1     	ldr	w1, [sp, #0x48]
  4d0dbc: b9000401     	str	w1, [x0, #0x4]
  4d0dc0: b9402be0     	ldr	w0, [sp, #0x28]
  4d0dc4: 528000e1     	mov	w1, #0x7                // =7
  4d0dc8: b9000001     	str	w1, [x0]
  4d0dcc: 1400000b     	b	0x4d0df8 <Scr_GetDvarInt(int, VariableValue*)+0x27c>
  4d0dd0: b94047e0     	ldr	w0, [sp, #0x44]
  4d0dd4: 11006000     	add	w0, w0, #0x18
  4d0dd8: 2a0003e0     	mov	w0, w0
  4d0ddc: b9402bf3     	ldr	w19, [sp, #0x28]
  4d0de0: 94001438     	bl	0x4d5ec0 <VariableUnion ghidra_bitcast<VariableUnion, int>(int const&)>
  4d0de4: b9000660     	str	w0, [x19, #0x4]
  4d0de8: b9402be0     	ldr	w0, [sp, #0x28]
  4d0dec: 528000e1     	mov	w1, #0x7                // =7
  4d0df0: b9000001     	str	w1, [x0]
  4d0df4: d503201f     	nop
  4d0df8: f9400bf3     	ldr	x19, [sp, #0x10]
  4d0dfc: a8c57bfd     	ldp	x29, x30, [sp], #0x50
  4d0e00: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

00923274 <Scr_InitSystem(int)>:
  923274: a9bb7bfd     	stp	x29, x30, [sp, #-0x50]!
  923278: 910003fd     	mov	x29, sp
  92327c: f9000bf3     	str	x19, [sp, #0x10]
  923280: b9002fe0     	str	w0, [sp, #0x2c]
  923284: 9100d3e0     	add	x0, sp, #0x34
  923288: 2a0003e1     	mov	w1, w0
  92328c: b9402fe0     	ldr	w0, [sp, #0x2c]
  923290: 97ebc674     	bl	0x414c60 <AllocVariable(int, unsigned int*)>
  923294: b9004fe0     	str	w0, [sp, #0x4c]
  923298: b9404fe0     	ldr	w0, [sp, #0x4c]
  92329c: 52800241     	mov	w1, #0x12               // =18
  9232a0: b9000401     	str	w1, [x0, #0x4]
  9232a4: b9404fe0     	ldr	w0, [sp, #0x4c]
  9232a8: 7900001f     	strh	wzr, [x0]
  9232ac: b94037e3     	ldr	w3, [sp, #0x34]
  9232b0: f0007ec1     	adrp	x1, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  9232b4: b9478c21     	ldr	w1, [x1, #0x78c]
  9232b8: b9402fe2     	ldr	w2, [sp, #0x2c]
  9232bc: 52800a80     	mov	w0, #0x54               // =84
  9232c0: 1b007c40     	mul	w0, w2, w0
  9232c4: 11004000     	add	w0, w0, #0x10
  9232c8: 93407c00     	sxtw	x0, w0
  9232cc: 8b000020     	add	x0, x1, x0
  9232d0: b9000403     	str	w3, [x0, #0x4]
  9232d4: 9100d3e0     	add	x0, sp, #0x34
  9232d8: 2a0003e1     	mov	w1, w0
  9232dc: b9402fe0     	ldr	w0, [sp, #0x2c]
  9232e0: 97ebc660     	bl	0x414c60 <AllocVariable(int, unsigned int*)>
  9232e4: b9004fe0     	str	w0, [sp, #0x4c]
  9232e8: b9004bff     	str	wzr, [sp, #0x48]
  9232ec: 910123e0     	add	x0, sp, #0x48
  9232f0: 97e7ca82     	bl	0x315cf8 <unnamed_type_u ghidra_bitcast<unnamed_type_u, int>(int const&)>
  9232f4: a90387e0     	stp	x0, x1, [sp, #0x38]
  9232f8: b9404ff3     	ldr	w19, [sp, #0x4c]
  9232fc: 9100e3e0     	add	x0, sp, #0x38
  923300: 97e7ca89     	bl	0x315d24 <unnamed_type_u__alt12 ghidra_bitcast<unnamed_type_u__alt12, unnamed_type_u>(unnamed_type_u const&)>
  923304: b9000260     	str	w0, [x19]
  923308: b9404fe0     	ldr	w0, [sp, #0x4c]
  92330c: 528002a1     	mov	w1, #0x15               // =21
  923310: b9000401     	str	w1, [x0, #0x4]
  923314: b94037e3     	ldr	w3, [sp, #0x34]
  923318: f0007ec1     	adrp	x1, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  92331c: b9478c21     	ldr	w1, [x1, #0x78c]
  923320: b9402fe2     	ldr	w2, [sp, #0x2c]
  923324: 52800a80     	mov	w0, #0x54               // =84
  923328: 1b007c40     	mul	w0, w2, w0
  92332c: 11004000     	add	w0, w0, #0x10
  923330: 93407c00     	sxtw	x0, w0
  923334: 8b000020     	add	x0, x1, x0
  923338: b9000803     	str	w3, [x0, #0x8]
  92333c: 9100d3e0     	add	x0, sp, #0x34
  923340: 2a0003e1     	mov	w1, w0
  923344: b9402fe0     	ldr	w0, [sp, #0x2c]
  923348: 97ebc646     	bl	0x414c60 <AllocVariable(int, unsigned int*)>
  92334c: b9004fe0     	str	w0, [sp, #0x4c]
  923350: b9404fe0     	ldr	w0, [sp, #0x4c]
  923354: 52800241     	mov	w1, #0x12               // =18
  923358: b9000401     	str	w1, [x0, #0x4]
  92335c: b9404fe0     	ldr	w0, [sp, #0x4c]
  923360: 7900001f     	strh	wzr, [x0]
  923364: b94037e3     	ldr	w3, [sp, #0x34]
  923368: f0007ec1     	adrp	x1, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  92336c: b9478c21     	ldr	w1, [x1, #0x78c]
  923370: b9402fe2     	ldr	w2, [sp, #0x2c]
  923374: 52800a80     	mov	w0, #0x54               // =84
  923378: 1b007c40     	mul	w0, w2, w0
  92337c: 11004000     	add	w0, w0, #0x10
  923380: 93407c00     	sxtw	x0, w0
  923384: 8b000020     	add	x0, x1, x0
  923388: b9000c03     	str	w3, [x0, #0xc]
  92338c: 9100d3e0     	add	x0, sp, #0x34
  923390: 2a0003e1     	mov	w1, w0
  923394: b9402fe0     	ldr	w0, [sp, #0x2c]
  923398: 97ebc632     	bl	0x414c60 <AllocVariable(int, unsigned int*)>
  92339c: b9004fe0     	str	w0, [sp, #0x4c]
  9233a0: b9404fe0     	ldr	w0, [sp, #0x4c]
  9233a4: 52800241     	mov	w1, #0x12               // =18
  9233a8: b9000401     	str	w1, [x0, #0x4]
  9233ac: b9404fe0     	ldr	w0, [sp, #0x4c]
  9233b0: 7900001f     	strh	wzr, [x0]
  9233b4: b94037e3     	ldr	w3, [sp, #0x34]
  9233b8: f0007ec1     	adrp	x1, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  9233bc: b9478c21     	ldr	w1, [x1, #0x78c]
  9233c0: b9402fe2     	ldr	w2, [sp, #0x2c]
  9233c4: 52800a80     	mov	w0, #0x54               // =84
  9233c8: 1b007c40     	mul	w0, w2, w0
  9233cc: 11008000     	add	w0, w0, #0x20
  9233d0: 93407c00     	sxtw	x0, w0
  9233d4: 8b000020     	add	x0, x1, x0
  9233d8: b9000403     	str	w3, [x0, #0x4]
  9233dc: f0007ec1     	adrp	x1, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  9233e0: b9478c21     	ldr	w1, [x1, #0x78c]
  9233e4: b9402fe2     	ldr	w2, [sp, #0x2c]
  9233e8: 52800a80     	mov	w0, #0x54               // =84
  9233ec: 1b007c40     	mul	w0, w2, w0
  9233f0: 11004000     	add	w0, w0, #0x10
  9233f4: 93407c00     	sxtw	x0, w0
  9233f8: b820683f     	str	wzr, [x1, x0]
  9233fc: d0007ec1     	adrp	x1, 0x18fd000 <_GLOBAL_OFFSET_TABLE_+0xa98>
  923400: b94c3021     	ldr	w1, [x1, #0xc30]
  923404: b9402fe0     	ldr	w0, [sp, #0x2c]
  923408: 531e7400     	lsl	w0, w0, #2
  92340c: 93407c00     	sxtw	x0, w0
  923410: 12800002     	mov	w2, #-0x1               // =-1
  923414: b8206822     	str	w2, [x1, x0]
  923418: d503201f     	nop
  92341c: f9400bf3     	ldr	x19, [sp, #0x10]
  923420: a8c57bfd     	ldp	x29, x30, [sp], #0x50
  923424: d65f03c0     	ret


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

001db2d4 <Actor_GetMethod(char**, int*, int*)>:
  1db2d4: d100c3ff     	sub	sp, sp, #0x30
  1db2d8: b9000fe0     	str	w0, [sp, #0xc]
  1db2dc: b9000be1     	str	w1, [sp, #0x8]
  1db2e0: b90007e2     	str	w2, [sp, #0x4]
  1db2e4: b9001fff     	str	wzr, [sp, #0x1c]
  1db2e8: b90023ff     	str	wzr, [sp, #0x20]
  1db2ec: f000b901     	adrp	x1, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  1db2f0: b94e9821     	ldr	w1, [x1, #0xe98]
  1db2f4: b94023e0     	ldr	w0, [sp, #0x20]
  1db2f8: 0b000020     	add	w0, w1, w0
  1db2fc: 2a0003e0     	mov	w0, w0
  1db300: b9400000     	ldr	w0, [x0]
  1db304: b90027e0     	str	w0, [sp, #0x24]
  1db308: b9400fe0     	ldr	w0, [sp, #0xc]
  1db30c: b9400000     	ldr	w0, [x0]
  1db310: b9002fe0     	str	w0, [sp, #0x2c]
  1db314: b9402fe0     	ldr	w0, [sp, #0x2c]
  1db318: 39400000     	ldrb	w0, [x0]
  1db31c: 39006be0     	strb	w0, [sp, #0x1a]
  1db320: b94027e0     	ldr	w0, [sp, #0x24]
  1db324: 39400000     	ldrb	w0, [x0]
  1db328: 39406be1     	ldrb	w1, [sp, #0x1a]
  1db32c: 6b00003f     	cmp	w1, w0
  1db330: 1a9f27e0     	cset	w0, lo
  1db334: 39006fe0     	strb	w0, [sp, #0x1b]
  1db338: b94027e0     	ldr	w0, [sp, #0x24]
  1db33c: 39400000     	ldrb	w0, [x0]
  1db340: 39406be1     	ldrb	w1, [sp, #0x1a]
  1db344: 6b00003f     	cmp	w1, w0
  1db348: 54000160     	b.eq	0x1db374 <Actor_GetMethod(char**, int*, int*)+0xa0>
  1db34c: d503201f     	nop
  1db350: 14000002     	b	0x1db358 <Actor_GetMethod(char**, int*, int*)+0x84>
  1db354: d503201f     	nop
  1db358: 39406fe1     	ldrb	w1, [sp, #0x1b]
  1db35c: 39406fe0     	ldrb	w0, [sp, #0x1b]
  1db360: 0b000020     	add	w0, w1, w0
  1db364: 52800021     	mov	w1, #0x1                // =1
  1db368: 4b000020     	sub	w0, w1, w0
  1db36c: b9002be0     	str	w0, [sp, #0x28]
  1db370: 14000022     	b	0x1db3f8 <Actor_GetMethod(char**, int*, int*)+0x124>
  1db374: 39406be0     	ldrb	w0, [sp, #0x1a]
  1db378: 7100001f     	cmp	w0, #0x0
  1db37c: 540003a0     	b.eq	0x1db3f0 <Actor_GetMethod(char**, int*, int*)+0x11c>
  1db380: b9402fe0     	ldr	w0, [sp, #0x2c]
  1db384: 39400400     	ldrb	w0, [x0, #0x1]
  1db388: 39006be0     	strb	w0, [sp, #0x1a]
  1db38c: b94027e0     	ldr	w0, [sp, #0x24]
  1db390: 11000400     	add	w0, w0, #0x1
  1db394: 2a0003e0     	mov	w0, w0
  1db398: 39400000     	ldrb	w0, [x0]
  1db39c: 39406be1     	ldrb	w1, [sp, #0x1a]
  1db3a0: 6b00003f     	cmp	w1, w0
  1db3a4: 1a9f27e0     	cset	w0, lo
  1db3a8: 39006fe0     	strb	w0, [sp, #0x1b]
  1db3ac: b94027e0     	ldr	w0, [sp, #0x24]
  1db3b0: 11000400     	add	w0, w0, #0x1
  1db3b4: 2a0003e0     	mov	w0, w0
  1db3b8: 39400000     	ldrb	w0, [x0]
  1db3bc: 39406be1     	ldrb	w1, [sp, #0x1a]
  1db3c0: 6b00003f     	cmp	w1, w0
  1db3c4: 54fffc81     	b.ne	0x1db354 <Actor_GetMethod(char**, int*, int*)+0x80>
  1db3c8: b9402fe0     	ldr	w0, [sp, #0x2c]
  1db3cc: 11000800     	add	w0, w0, #0x2
  1db3d0: b9002fe0     	str	w0, [sp, #0x2c]
  1db3d4: b94027e0     	ldr	w0, [sp, #0x24]
  1db3d8: 11000800     	add	w0, w0, #0x2
  1db3dc: b90027e0     	str	w0, [sp, #0x24]
  1db3e0: 39406be0     	ldrb	w0, [sp, #0x1a]
  1db3e4: 7100001f     	cmp	w0, #0x0
  1db3e8: 54fff961     	b.ne	0x1db314 <Actor_GetMethod(char**, int*, int*)+0x40>
  1db3ec: 14000002     	b	0x1db3f4 <Actor_GetMethod(char**, int*, int*)+0x120>
  1db3f0: d503201f     	nop
  1db3f4: b9002bff     	str	wzr, [sp, #0x28]
  1db3f8: b9402be0     	ldr	w0, [sp, #0x28]
  1db3fc: 7100001f     	cmp	w0, #0x0
  1db400: 54000661     	b.ne	0x1db4cc <Actor_GetMethod(char**, int*, int*)+0x1f8>
  1db404: f000b902     	adrp	x2, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  1db408: b94e9842     	ldr	w2, [x2, #0xe98]
  1db40c: b9401fe1     	ldr	w1, [sp, #0x1c]
  1db410: 2a0103e0     	mov	w0, w1
  1db414: 531f7800     	lsl	w0, w0, #1
  1db418: 0b010000     	add	w0, w0, w1
  1db41c: 531d7000     	lsl	w0, w0, #3
  1db420: 93407c00     	sxtw	x0, w0
  1db424: 8b000040     	add	x0, x2, x0
  1db428: b9400800     	ldr	w0, [x0, #0x8]
  1db42c: b9002be0     	str	w0, [sp, #0x28]
  1db430: f000b902     	adrp	x2, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  1db434: b94e9842     	ldr	w2, [x2, #0xe98]
  1db438: b9401fe1     	ldr	w1, [sp, #0x1c]
  1db43c: 2a0103e0     	mov	w0, w1
  1db440: 531f7800     	lsl	w0, w0, #1
  1db444: 0b010000     	add	w0, w0, w1
  1db448: 531d7000     	lsl	w0, w0, #3
  1db44c: 93407c00     	sxtw	x0, w0
  1db450: b8606841     	ldr	w1, [x2, x0]
  1db454: b9400fe0     	ldr	w0, [sp, #0xc]
  1db458: b9000001     	str	w1, [x0]
  1db45c: b9400be0     	ldr	w0, [sp, #0x8]
  1db460: b9402be1     	ldr	w1, [sp, #0x28]
  1db464: b9000001     	str	w1, [x0]
  1db468: f000b902     	adrp	x2, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  1db46c: b94e9842     	ldr	w2, [x2, #0xe98]
  1db470: b9401fe1     	ldr	w1, [sp, #0x1c]
  1db474: 2a0103e0     	mov	w0, w1
  1db478: 531f7800     	lsl	w0, w0, #1
  1db47c: 0b010000     	add	w0, w0, w1
  1db480: 531d7000     	lsl	w0, w0, #3
  1db484: 11004000     	add	w0, w0, #0x10
  1db488: 93407c00     	sxtw	x0, w0
  1db48c: b8606840     	ldr	w0, [x2, x0]
  1db490: b90017e0     	str	w0, [sp, #0x14]
  1db494: f000b902     	adrp	x2, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  1db498: b94e9842     	ldr	w2, [x2, #0xe98]
  1db49c: b9401fe1     	ldr	w1, [sp, #0x1c]
  1db4a0: 2a0103e0     	mov	w0, w1
  1db4a4: 531f7800     	lsl	w0, w0, #1
  1db4a8: 0b010000     	add	w0, w0, w1
  1db4ac: 531d7000     	lsl	w0, w0, #3
  1db4b0: 93407c00     	sxtw	x0, w0
  1db4b4: 8b000040     	add	x0, x2, x0
  1db4b8: b9400c01     	ldr	w1, [x0, #0xc]
  1db4bc: b94007e0     	ldr	w0, [sp, #0x4]
  1db4c0: b9000001     	str	w1, [x0]
  1db4c4: b94017e0     	ldr	w0, [sp, #0x14]
  1db4c8: 1400000b     	b	0x1db4f4 <Actor_GetMethod(char**, int*, int*)+0x220>
  1db4cc: b94023e0     	ldr	w0, [sp, #0x20]
  1db4d0: 11006000     	add	w0, w0, #0x18
  1db4d4: b90023e0     	str	w0, [sp, #0x20]
  1db4d8: b9401fe0     	ldr	w0, [sp, #0x1c]
  1db4dc: 11000400     	add	w0, w0, #0x1
  1db4e0: b9001fe0     	str	w0, [sp, #0x1c]
  1db4e4: b94023e0     	ldr	w0, [sp, #0x20]
  1db4e8: 7128dc1f     	cmp	w0, #0xa37
  1db4ec: 54fff009     	b.ls	0x1db2ec <Actor_GetMethod(char**, int*, int*)+0x18>
  1db4f0: d2800000     	mov	x0, #0x0                // =0
  1db4f4: 9100c3ff     	add	sp, sp, #0x30
  1db4f8: d65f03c0     	ret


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

00a696ac <Scr_GetFunction(char**, int*, int*, int*)>:
  a696ac: a9bc7bfd     	stp	x29, x30, [sp, #-0x40]!
  a696b0: 910003fd     	mov	x29, sp
  a696b4: b9001fe0     	str	w0, [sp, #0x1c]
  a696b8: b9001be1     	str	w1, [sp, #0x18]
  a696bc: b90017e2     	str	w2, [sp, #0x14]
  a696c0: b90013e3     	str	w3, [sp, #0x10]
  a696c4: b9002fff     	str	wzr, [sp, #0x2c]
  a696c8: b90033ff     	str	wzr, [sp, #0x30]
  a696cc: b00074a1     	adrp	x1, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  a696d0: b948e821     	ldr	w1, [x1, #0x8e8]
  a696d4: b94033e0     	ldr	w0, [sp, #0x30]
  a696d8: 0b000020     	add	w0, w1, w0
  a696dc: 2a0003e0     	mov	w0, w0
  a696e0: b9400000     	ldr	w0, [x0]
  a696e4: b90037e0     	str	w0, [sp, #0x34]
  a696e8: b9401fe0     	ldr	w0, [sp, #0x1c]
  a696ec: b9400000     	ldr	w0, [x0]
  a696f0: b9003fe0     	str	w0, [sp, #0x3c]
  a696f4: b9403fe0     	ldr	w0, [sp, #0x3c]
  a696f8: 39400000     	ldrb	w0, [x0]
  a696fc: 3900abe0     	strb	w0, [sp, #0x2a]
  a69700: b94037e0     	ldr	w0, [sp, #0x34]
  a69704: 39400000     	ldrb	w0, [x0]
  a69708: 3940abe1     	ldrb	w1, [sp, #0x2a]
  a6970c: 6b00003f     	cmp	w1, w0
  a69710: 1a9f27e0     	cset	w0, lo
  a69714: 3900afe0     	strb	w0, [sp, #0x2b]
  a69718: b94037e0     	ldr	w0, [sp, #0x34]
  a6971c: 39400000     	ldrb	w0, [x0]
  a69720: 3940abe1     	ldrb	w1, [sp, #0x2a]
  a69724: 6b00003f     	cmp	w1, w0
  a69728: 54000160     	b.eq	0xa69754 <Scr_GetFunction(char**, int*, int*, int*)+0xa8>
  a6972c: d503201f     	nop
  a69730: 14000002     	b	0xa69738 <Scr_GetFunction(char**, int*, int*, int*)+0x8c>
  a69734: d503201f     	nop
  a69738: 3940afe1     	ldrb	w1, [sp, #0x2b]
  a6973c: 3940afe0     	ldrb	w0, [sp, #0x2b]
  a69740: 0b000020     	add	w0, w1, w0
  a69744: 52800021     	mov	w1, #0x1                // =1
  a69748: 4b000020     	sub	w0, w1, w0
  a6974c: b9003be0     	str	w0, [sp, #0x38]
  a69750: 14000022     	b	0xa697d8 <Scr_GetFunction(char**, int*, int*, int*)+0x12c>
  a69754: 3940abe0     	ldrb	w0, [sp, #0x2a]
  a69758: 7100001f     	cmp	w0, #0x0
  a6975c: 540003a0     	b.eq	0xa697d0 <Scr_GetFunction(char**, int*, int*, int*)+0x124>
  a69760: b9403fe0     	ldr	w0, [sp, #0x3c]
  a69764: 39400400     	ldrb	w0, [x0, #0x1]
  a69768: 3900abe0     	strb	w0, [sp, #0x2a]
  a6976c: b94037e0     	ldr	w0, [sp, #0x34]
  a69770: 11000400     	add	w0, w0, #0x1
  a69774: 2a0003e0     	mov	w0, w0
  a69778: 39400000     	ldrb	w0, [x0]
  a6977c: 3940abe1     	ldrb	w1, [sp, #0x2a]
  a69780: 6b00003f     	cmp	w1, w0
  a69784: 1a9f27e0     	cset	w0, lo
  a69788: 3900afe0     	strb	w0, [sp, #0x2b]
  a6978c: b94037e0     	ldr	w0, [sp, #0x34]
  a69790: 11000400     	add	w0, w0, #0x1
  a69794: 2a0003e0     	mov	w0, w0
  a69798: 39400000     	ldrb	w0, [x0]
  a6979c: 3940abe1     	ldrb	w1, [sp, #0x2a]
  a697a0: 6b00003f     	cmp	w1, w0
  a697a4: 54fffc81     	b.ne	0xa69734 <Scr_GetFunction(char**, int*, int*, int*)+0x88>
  a697a8: b9403fe0     	ldr	w0, [sp, #0x3c]
  a697ac: 11000800     	add	w0, w0, #0x2
  a697b0: b9003fe0     	str	w0, [sp, #0x3c]
  a697b4: b94037e0     	ldr	w0, [sp, #0x34]
  a697b8: 11000800     	add	w0, w0, #0x2
  a697bc: b90037e0     	str	w0, [sp, #0x34]
  a697c0: 3940abe0     	ldrb	w0, [sp, #0x2a]
  a697c4: 7100001f     	cmp	w0, #0x0
  a697c8: 54fff961     	b.ne	0xa696f4 <Scr_GetFunction(char**, int*, int*, int*)+0x48>
  a697cc: 14000002     	b	0xa697d4 <Scr_GetFunction(char**, int*, int*, int*)+0x128>
  a697d0: d503201f     	nop
  a697d4: b9003bff     	str	wzr, [sp, #0x38]
  a697d8: b9403be0     	ldr	w0, [sp, #0x38]
  a697dc: 7100001f     	cmp	w0, #0x0
  a697e0: 54000801     	b.ne	0xa698e0 <Scr_GetFunction(char**, int*, int*, int*)+0x234>
  a697e4: b00074a2     	adrp	x2, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  a697e8: b948e842     	ldr	w2, [x2, #0x8e8]
  a697ec: b9402fe1     	ldr	w1, [sp, #0x2c]
  a697f0: 2a0103e0     	mov	w0, w1
  a697f4: 531f7800     	lsl	w0, w0, #1
  a697f8: 0b010000     	add	w0, w0, w1
  a697fc: 531d7000     	lsl	w0, w0, #3
  a69800: 11004000     	add	w0, w0, #0x10
  a69804: 93407c00     	sxtw	x0, w0
  a69808: 8b000040     	add	x0, x2, x0
  a6980c: b9400400     	ldr	w0, [x0, #0x4]
  a69810: b9003be0     	str	w0, [sp, #0x38]
  a69814: b00074a2     	adrp	x2, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  a69818: b948e842     	ldr	w2, [x2, #0x8e8]
  a6981c: b9402fe1     	ldr	w1, [sp, #0x2c]
  a69820: 2a0103e0     	mov	w0, w1
  a69824: 531f7800     	lsl	w0, w0, #1
  a69828: 0b010000     	add	w0, w0, w1
  a6982c: 531d7000     	lsl	w0, w0, #3
  a69830: 93407c00     	sxtw	x0, w0
  a69834: b8606841     	ldr	w1, [x2, x0]
  a69838: b9401fe0     	ldr	w0, [sp, #0x1c]
  a6983c: b9000001     	str	w1, [x0]
  a69840: b9401be0     	ldr	w0, [sp, #0x18]
  a69844: b9403be1     	ldr	w1, [sp, #0x38]
  a69848: b9000001     	str	w1, [x0]
  a6984c: b00074a2     	adrp	x2, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  a69850: b948e842     	ldr	w2, [x2, #0x8e8]
  a69854: b9402fe1     	ldr	w1, [sp, #0x2c]
  a69858: 2a0103e0     	mov	w0, w1
  a6985c: 531f7800     	lsl	w0, w0, #1
  a69860: 0b010000     	add	w0, w0, w1
  a69864: 531d7000     	lsl	w0, w0, #3
  a69868: 93407c00     	sxtw	x0, w0
  a6986c: 8b000040     	add	x0, x2, x0
  a69870: b9400801     	ldr	w1, [x0, #0x8]
  a69874: b94017e0     	ldr	w0, [sp, #0x14]
  a69878: b9000001     	str	w1, [x0]
  a6987c: b00074a2     	adrp	x2, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  a69880: b948e842     	ldr	w2, [x2, #0x8e8]
  a69884: b9402fe1     	ldr	w1, [sp, #0x2c]
  a69888: 2a0103e0     	mov	w0, w1
  a6988c: 531f7800     	lsl	w0, w0, #1
  a69890: 0b010000     	add	w0, w0, w1
  a69894: 531d7000     	lsl	w0, w0, #3
  a69898: 11004000     	add	w0, w0, #0x10
  a6989c: 93407c00     	sxtw	x0, w0
  a698a0: b8606840     	ldr	w0, [x2, x0]
  a698a4: b90027e0     	str	w0, [sp, #0x24]
  a698a8: b00074a2     	adrp	x2, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  a698ac: b948e842     	ldr	w2, [x2, #0x8e8]
  a698b0: b9402fe1     	ldr	w1, [sp, #0x2c]
  a698b4: 2a0103e0     	mov	w0, w1
  a698b8: 531f7800     	lsl	w0, w0, #1
  a698bc: 0b010000     	add	w0, w0, w1
  a698c0: 531d7000     	lsl	w0, w0, #3
  a698c4: 93407c00     	sxtw	x0, w0
  a698c8: 8b000040     	add	x0, x2, x0
  a698cc: b9400c01     	ldr	w1, [x0, #0xc]
  a698d0: b94013e0     	ldr	w0, [sp, #0x10]
  a698d4: b9000001     	str	w1, [x0]
  a698d8: b94027e0     	ldr	w0, [sp, #0x24]
  a698dc: 1400013f     	b	0xa69dd8 <Scr_GetFunction(char**, int*, int*, int*)+0x72c>
  a698e0: b94033e0     	ldr	w0, [sp, #0x30]
  a698e4: 11006000     	add	w0, w0, #0x18
  a698e8: b90033e0     	str	w0, [sp, #0x30]
  a698ec: b9402fe0     	ldr	w0, [sp, #0x2c]
  a698f0: 11000400     	add	w0, w0, #0x1
  a698f4: b9002fe0     	str	w0, [sp, #0x2c]
  a698f8: b94033e1     	ldr	w1, [sp, #0x30]
  a698fc: 5283e9e0     	mov	w0, #0x1f4f             // =8015
  a69900: 6b00003f     	cmp	w1, w0
  a69904: 54ffee49     	b.ls	0xa696cc <Scr_GetFunction(char**, int*, int*, int*)+0x20>
  a69908: b9002fff     	str	wzr, [sp, #0x2c]
  a6990c: b90033ff     	str	wzr, [sp, #0x30]
  a69910: f00074c1     	adrp	x1, 0x1904000 <_GLOBAL_OFFSET_TABLE_+0x7a98>
  a69914: b94a4c21     	ldr	w1, [x1, #0xa4c]
  a69918: b94033e0     	ldr	w0, [sp, #0x30]
  a6991c: 0b000020     	add	w0, w1, w0
  a69920: 2a0003e0     	mov	w0, w0
  a69924: b9400000     	ldr	w0, [x0]
  a69928: b90037e0     	str	w0, [sp, #0x34]
  a6992c: b9401fe0     	ldr	w0, [sp, #0x1c]
  a69930: b9400000     	ldr	w0, [x0]
  a69934: b9003fe0     	str	w0, [sp, #0x3c]
  a69938: b9403fe0     	ldr	w0, [sp, #0x3c]
  a6993c: 39400000     	ldrb	w0, [x0]
  a69940: 3900abe0     	strb	w0, [sp, #0x2a]
  a69944: b94037e0     	ldr	w0, [sp, #0x34]
  a69948: 39400000     	ldrb	w0, [x0]
  a6994c: 3940abe1     	ldrb	w1, [sp, #0x2a]
  a69950: 6b00003f     	cmp	w1, w0
  a69954: 1a9f27e0     	cset	w0, lo
  a69958: 3900afe0     	strb	w0, [sp, #0x2b]
  a6995c: b94037e0     	ldr	w0, [sp, #0x34]
  a69960: 39400000     	ldrb	w0, [x0]
  a69964: 3940abe1     	ldrb	w1, [sp, #0x2a]
  a69968: 6b00003f     	cmp	w1, w0
  a6996c: 54000160     	b.eq	0xa69998 <Scr_GetFunction(char**, int*, int*, int*)+0x2ec>
  a69970: d503201f     	nop
  a69974: 14000002     	b	0xa6997c <Scr_GetFunction(char**, int*, int*, int*)+0x2d0>
  a69978: d503201f     	nop
  a6997c: 3940afe1     	ldrb	w1, [sp, #0x2b]
  a69980: 3940afe0     	ldrb	w0, [sp, #0x2b]
  a69984: 0b000020     	add	w0, w1, w0
  a69988: 52800021     	mov	w1, #0x1                // =1
  a6998c: 4b000020     	sub	w0, w1, w0
  a69990: b9003be0     	str	w0, [sp, #0x38]
  a69994: 14000022     	b	0xa69a1c <Scr_GetFunction(char**, int*, int*, int*)+0x370>
  a69998: 3940abe0     	ldrb	w0, [sp, #0x2a]
  a6999c: 7100001f     	cmp	w0, #0x0
  a699a0: 540003a0     	b.eq	0xa69a14 <Scr_GetFunction(char**, int*, int*, int*)+0x368>
  a699a4: b9403fe0     	ldr	w0, [sp, #0x3c]
  a699a8: 39400400     	ldrb	w0, [x0, #0x1]
  a699ac: 3900abe0     	strb	w0, [sp, #0x2a]
  a699b0: b94037e0     	ldr	w0, [sp, #0x34]
  a699b4: 11000400     	add	w0, w0, #0x1
  a699b8: 2a0003e0     	mov	w0, w0
  a699bc: 39400000     	ldrb	w0, [x0]
  a699c0: 3940abe1     	ldrb	w1, [sp, #0x2a]
  a699c4: 6b00003f     	cmp	w1, w0
  a699c8: 1a9f27e0     	cset	w0, lo
  a699cc: 3900afe0     	strb	w0, [sp, #0x2b]
  a699d0: b94037e0     	ldr	w0, [sp, #0x34]
  a699d4: 11000400     	add	w0, w0, #0x1
  a699d8: 2a0003e0     	mov	w0, w0
  a699dc: 39400000     	ldrb	w0, [x0]
  a699e0: 3940abe1     	ldrb	w1, [sp, #0x2a]
  a699e4: 6b00003f     	cmp	w1, w0
  a699e8: 54fffc81     	b.ne	0xa69978 <Scr_GetFunction(char**, int*, int*, int*)+0x2cc>
  a699ec: b9403fe0     	ldr	w0, [sp, #0x3c]
  a699f0: 11000800     	add	w0, w0, #0x2
  a699f4: b9003fe0     	str	w0, [sp, #0x3c]
  a699f8: b94037e0     	ldr	w0, [sp, #0x34]
  a699fc: 11000800     	add	w0, w0, #0x2
  a69a00: b90037e0     	str	w0, [sp, #0x34]
  a69a04: 3940abe0     	ldrb	w0, [sp, #0x2a]
  a69a08: 7100001f     	cmp	w0, #0x0
  a69a0c: 54fff961     	b.ne	0xa69938 <Scr_GetFunction(char**, int*, int*, int*)+0x28c>
  a69a10: 14000002     	b	0xa69a18 <Scr_GetFunction(char**, int*, int*, int*)+0x36c>
  a69a14: d503201f     	nop
  a69a18: b9003bff     	str	wzr, [sp, #0x38]
  a69a1c: b9403be0     	ldr	w0, [sp, #0x38]
  a69a20: 7100001f     	cmp	w0, #0x0
  a69a24: 54001b81     	b.ne	0xa69d94 <Scr_GetFunction(char**, int*, int*, int*)+0x6e8>
  a69a28: f00074c2     	adrp	x2, 0x1904000 <_GLOBAL_OFFSET_TABLE_+0x7a98>
  a69a2c: b94a4c42     	ldr	w2, [x2, #0xa4c]
  a69a30: b9402fe1     	ldr	w1, [sp, #0x2c]
  a69a34: 2a0103e0     	mov	w0, w1
  a69a38: 531f7800     	lsl	w0, w0, #1
  a69a3c: 0b010000     	add	w0, w0, w1
  a69a40: 531d7000     	lsl	w0, w0, #3
  a69a44: 11004000     	add	w0, w0, #0x10
  a69a48: 93407c00     	sxtw	x0, w0
  a69a4c: 8b000040     	add	x0, x2, x0
  a69a50: b9400400     	ldr	w0, [x0, #0x4]
  a69a54: b9003be0     	str	w0, [sp, #0x38]
  a69a58: f00074c2     	adrp	x2, 0x1904000 <_GLOBAL_OFFSET_TABLE_+0x7a98>
  a69a5c: b94a4c42     	ldr	w2, [x2, #0xa4c]
  a69a60: b9402fe1     	ldr	w1, [sp, #0x2c]
  a69a64: 2a0103e0     	mov	w0, w1
  a69a68: 531f7800     	lsl	w0, w0, #1
  a69a6c: 0b010000     	add	w0, w0, w1
  a69a70: 531d7000     	lsl	w0, w0, #3
  a69a74: 93407c00     	sxtw	x0, w0
  a69a78: b8606841     	ldr	w1, [x2, x0]
  a69a7c: b9401fe0     	ldr	w0, [sp, #0x1c]
  a69a80: b9000001     	str	w1, [x0]
  a69a84: b9401be0     	ldr	w0, [sp, #0x18]
  a69a88: b9403be1     	ldr	w1, [sp, #0x38]
  a69a8c: b9000001     	str	w1, [x0]
  a69a90: f00074c2     	adrp	x2, 0x1904000 <_GLOBAL_OFFSET_TABLE_+0x7a98>
  a69a94: b94a4c42     	ldr	w2, [x2, #0xa4c]
  a69a98: b9402fe1     	ldr	w1, [sp, #0x2c]
  a69a9c: 2a0103e0     	mov	w0, w1
  a69aa0: 531f7800     	lsl	w0, w0, #1
  a69aa4: 0b010000     	add	w0, w0, w1
  a69aa8: 531d7000     	lsl	w0, w0, #3
  a69aac: 93407c00     	sxtw	x0, w0
  a69ab0: 8b000040     	add	x0, x2, x0
  a69ab4: b9400801     	ldr	w1, [x0, #0x8]
  a69ab8: b94017e0     	ldr	w0, [sp, #0x14]
  a69abc: b9000001     	str	w1, [x0]
  a69ac0: f00074c2     	adrp	x2, 0x1904000 <_GLOBAL_OFFSET_TABLE_+0x7a98>
  a69ac4: b94a4c42     	ldr	w2, [x2, #0xa4c]
  a69ac8: b9402fe1     	ldr	w1, [sp, #0x2c]
  a69acc: 2a0103e0     	mov	w0, w1
  a69ad0: 531f7800     	lsl	w0, w0, #1
  a69ad4: 0b010000     	add	w0, w0, w1
  a69ad8: 531d7000     	lsl	w0, w0, #3
  a69adc: 11004000     	add	w0, w0, #0x10
  a69ae0: 93407c00     	sxtw	x0, w0
  a69ae4: b8606840     	ldr	w0, [x2, x0]
  a69ae8: b90027e0     	str	w0, [sp, #0x24]
  a69aec: f00074c2     	adrp	x2, 0x1904000 <_GLOBAL_OFFSET_TABLE_+0x7a98>
  a69af0: b94a4c42     	ldr	w2, [x2, #0xa4c]
  a69af4: b9402fe1     	ldr	w1, [sp, #0x2c]
  a69af8: 2a0103e0     	mov	w0, w1
  a69afc: 531f7800     	lsl	w0, w0, #1
  a69b00: 0b010000     	add	w0, w0, w1
  a69b04: 531d7000     	lsl	w0, w0, #3
  a69b08: 93407c00     	sxtw	x0, w0
  a69b0c: 8b000040     	add	x0, x2, x0
  a69b10: b9400c01     	ldr	w1, [x0, #0xc]
  a69b14: b94013e0     	ldr	w0, [sp, #0x10]
  a69b18: b9000001     	str	w1, [x0]
  a69b1c: f00074c2     	adrp	x2, 0x1904000 <_GLOBAL_OFFSET_TABLE_+0x7a98>
  a69b20: b94a4c42     	ldr	w2, [x2, #0xa4c]
  a69b24: b9402fe1     	ldr	w1, [sp, #0x2c]
  a69b28: 2a0103e0     	mov	w0, w1
  a69b2c: 531f7800     	lsl	w0, w0, #1
  a69b30: 0b010000     	add	w0, w0, w1
  a69b34: 531d7000     	lsl	w0, w0, #3
  a69b38: 93407c00     	sxtw	x0, w0
  a69b3c: b8606840     	ldr	w0, [x2, x0]
  a69b40: f100001f     	cmp	x0, #0x0
  a69b44: 54001240     	b.eq	0xa69d8c <Scr_GetFunction(char**, int*, int*, int*)+0x6e0>
  a69b48: f00074c2     	adrp	x2, 0x1904000 <_GLOBAL_OFFSET_TABLE_+0x7a98>
  a69b4c: b94a4c42     	ldr	w2, [x2, #0xa4c]
  a69b50: b9402fe1     	ldr	w1, [sp, #0x2c]
  a69b54: 2a0103e0     	mov	w0, w1
  a69b58: 531f7800     	lsl	w0, w0, #1
  a69b5c: 0b010000     	add	w0, w0, w1
  a69b60: 531d7000     	lsl	w0, w0, #3
  a69b64: 93407c00     	sxtw	x0, w0
  a69b68: b8606840     	ldr	w0, [x2, x0]
  a69b6c: 39c00000     	ldrsb	w0, [x0]
  a69b70: 7101c81f     	cmp	w0, #0x72
  a69b74: 540010c1     	b.ne	0xa69d8c <Scr_GetFunction(char**, int*, int*, int*)+0x6e0>
  a69b78: f00074c2     	adrp	x2, 0x1904000 <_GLOBAL_OFFSET_TABLE_+0x7a98>
  a69b7c: b94a4c42     	ldr	w2, [x2, #0xa4c]
  a69b80: b9402fe1     	ldr	w1, [sp, #0x2c]
  a69b84: 2a0103e0     	mov	w0, w1
  a69b88: 531f7800     	lsl	w0, w0, #1
  a69b8c: 0b010000     	add	w0, w0, w1
  a69b90: 531d7000     	lsl	w0, w0, #3
  a69b94: 93407c00     	sxtw	x0, w0
  a69b98: b8606840     	ldr	w0, [x2, x0]
  a69b9c: 11000400     	add	w0, w0, #0x1
  a69ba0: 2a0003e0     	mov	w0, w0
  a69ba4: 39c00000     	ldrsb	w0, [x0]
  a69ba8: 7101841f     	cmp	w0, #0x61
  a69bac: 54000f01     	b.ne	0xa69d8c <Scr_GetFunction(char**, int*, int*, int*)+0x6e0>
  a69bb0: f00074c2     	adrp	x2, 0x1904000 <_GLOBAL_OFFSET_TABLE_+0x7a98>
  a69bb4: b94a4c42     	ldr	w2, [x2, #0xa4c]
  a69bb8: b9402fe1     	ldr	w1, [sp, #0x2c]
  a69bbc: 2a0103e0     	mov	w0, w1
  a69bc0: 531f7800     	lsl	w0, w0, #1
  a69bc4: 0b010000     	add	w0, w0, w1
  a69bc8: 531d7000     	lsl	w0, w0, #3
  a69bcc: 93407c00     	sxtw	x0, w0
  a69bd0: b8606840     	ldr	w0, [x2, x0]
  a69bd4: 11000800     	add	w0, w0, #0x2
  a69bd8: 2a0003e0     	mov	w0, w0
  a69bdc: 39c00000     	ldrsb	w0, [x0]
  a69be0: 7101b81f     	cmp	w0, #0x6e
  a69be4: 54000d41     	b.ne	0xa69d8c <Scr_GetFunction(char**, int*, int*, int*)+0x6e0>
  a69be8: f00074c2     	adrp	x2, 0x1904000 <_GLOBAL_OFFSET_TABLE_+0x7a98>
  a69bec: b94a4c42     	ldr	w2, [x2, #0xa4c]
  a69bf0: b9402fe1     	ldr	w1, [sp, #0x2c]
  a69bf4: 2a0103e0     	mov	w0, w1
  a69bf8: 531f7800     	lsl	w0, w0, #1
  a69bfc: 0b010000     	add	w0, w0, w1
  a69c00: 531d7000     	lsl	w0, w0, #3
  a69c04: 93407c00     	sxtw	x0, w0
  a69c08: b8606840     	ldr	w0, [x2, x0]
  a69c0c: 11000c00     	add	w0, w0, #0x3
  a69c10: 2a0003e0     	mov	w0, w0
  a69c14: 39c00000     	ldrsb	w0, [x0]
  a69c18: 7101901f     	cmp	w0, #0x64
  a69c1c: 54000b81     	b.ne	0xa69d8c <Scr_GetFunction(char**, int*, int*, int*)+0x6e0>
  a69c20: f00074c2     	adrp	x2, 0x1904000 <_GLOBAL_OFFSET_TABLE_+0x7a98>
  a69c24: b94a4c42     	ldr	w2, [x2, #0xa4c]
  a69c28: b9402fe1     	ldr	w1, [sp, #0x2c]
  a69c2c: 2a0103e0     	mov	w0, w1
  a69c30: 531f7800     	lsl	w0, w0, #1
  a69c34: 0b010000     	add	w0, w0, w1
  a69c38: 531d7000     	lsl	w0, w0, #3
  a69c3c: 93407c00     	sxtw	x0, w0
  a69c40: b8606840     	ldr	w0, [x2, x0]
  a69c44: 11001000     	add	w0, w0, #0x4
  a69c48: 2a0003e0     	mov	w0, w0
  a69c4c: 39c00000     	ldrsb	w0, [x0]
  a69c50: 7101bc1f     	cmp	w0, #0x6f
  a69c54: 540009c1     	b.ne	0xa69d8c <Scr_GetFunction(char**, int*, int*, int*)+0x6e0>
  a69c58: f00074c2     	adrp	x2, 0x1904000 <_GLOBAL_OFFSET_TABLE_+0x7a98>
  a69c5c: b94a4c42     	ldr	w2, [x2, #0xa4c]
  a69c60: b9402fe1     	ldr	w1, [sp, #0x2c]
  a69c64: 2a0103e0     	mov	w0, w1
  a69c68: 531f7800     	lsl	w0, w0, #1
  a69c6c: 0b010000     	add	w0, w0, w1
  a69c70: 531d7000     	lsl	w0, w0, #3
  a69c74: 93407c00     	sxtw	x0, w0
  a69c78: b8606840     	ldr	w0, [x2, x0]
  a69c7c: 11001400     	add	w0, w0, #0x5
  a69c80: 2a0003e0     	mov	w0, w0
  a69c84: 39c00000     	ldrsb	w0, [x0]
  a69c88: 7101b41f     	cmp	w0, #0x6d
  a69c8c: 54000801     	b.ne	0xa69d8c <Scr_GetFunction(char**, int*, int*, int*)+0x6e0>
  a69c90: f00074c2     	adrp	x2, 0x1904000 <_GLOBAL_OFFSET_TABLE_+0x7a98>
  a69c94: b94a4c42     	ldr	w2, [x2, #0xa4c]
  a69c98: b9402fe1     	ldr	w1, [sp, #0x2c]
  a69c9c: 2a0103e0     	mov	w0, w1
  a69ca0: 531f7800     	lsl	w0, w0, #1
  a69ca4: 0b010000     	add	w0, w0, w1
  a69ca8: 531d7000     	lsl	w0, w0, #3
  a69cac: 93407c00     	sxtw	x0, w0
  a69cb0: b8606840     	ldr	w0, [x2, x0]
  a69cb4: 11001800     	add	w0, w0, #0x6
  a69cb8: 2a0003e0     	mov	w0, w0
  a69cbc: 39c00000     	ldrsb	w0, [x0]
  a69cc0: 7101a41f     	cmp	w0, #0x69
  a69cc4: 54000641     	b.ne	0xa69d8c <Scr_GetFunction(char**, int*, int*, int*)+0x6e0>
  a69cc8: f00074c2     	adrp	x2, 0x1904000 <_GLOBAL_OFFSET_TABLE_+0x7a98>
  a69ccc: b94a4c42     	ldr	w2, [x2, #0xa4c]
  a69cd0: b9402fe1     	ldr	w1, [sp, #0x2c]
  a69cd4: 2a0103e0     	mov	w0, w1
  a69cd8: 531f7800     	lsl	w0, w0, #1
  a69cdc: 0b010000     	add	w0, w0, w1
  a69ce0: 531d7000     	lsl	w0, w0, #3
  a69ce4: 93407c00     	sxtw	x0, w0
  a69ce8: b8606840     	ldr	w0, [x2, x0]
  a69cec: 11001c00     	add	w0, w0, #0x7
  a69cf0: 2a0003e0     	mov	w0, w0
  a69cf4: 39c00000     	ldrsb	w0, [x0]
  a69cf8: 7101b81f     	cmp	w0, #0x6e
  a69cfc: 54000481     	b.ne	0xa69d8c <Scr_GetFunction(char**, int*, int*, int*)+0x6e0>
  a69d00: f00074c2     	adrp	x2, 0x1904000 <_GLOBAL_OFFSET_TABLE_+0x7a98>
  a69d04: b94a4c42     	ldr	w2, [x2, #0xa4c]
  a69d08: b9402fe1     	ldr	w1, [sp, #0x2c]
  a69d0c: 2a0103e0     	mov	w0, w1
  a69d10: 531f7800     	lsl	w0, w0, #1
  a69d14: 0b010000     	add	w0, w0, w1
  a69d18: 531d7000     	lsl	w0, w0, #3
  a69d1c: 93407c00     	sxtw	x0, w0
  a69d20: b8606840     	ldr	w0, [x2, x0]
  a69d24: 11002000     	add	w0, w0, #0x8
  a69d28: 2a0003e0     	mov	w0, w0
  a69d2c: 39c00000     	ldrsb	w0, [x0]
  a69d30: 7101d01f     	cmp	w0, #0x74
  a69d34: 540002c1     	b.ne	0xa69d8c <Scr_GetFunction(char**, int*, int*, int*)+0x6e0>
  a69d38: f00074c2     	adrp	x2, 0x1904000 <_GLOBAL_OFFSET_TABLE_+0x7a98>
  a69d3c: b94a4c42     	ldr	w2, [x2, #0xa4c]
  a69d40: b9402fe1     	ldr	w1, [sp, #0x2c]
  a69d44: 2a0103e0     	mov	w0, w1
  a69d48: 531f7800     	lsl	w0, w0, #1
  a69d4c: 0b010000     	add	w0, w0, w1
  a69d50: 531d7000     	lsl	w0, w0, #3
  a69d54: 93407c00     	sxtw	x0, w0
  a69d58: b8606840     	ldr	w0, [x2, x0]
  a69d5c: 11002400     	add	w0, w0, #0x9
  a69d60: 2a0003e0     	mov	w0, w0
  a69d64: 39c00000     	ldrsb	w0, [x0]
  a69d68: 7100001f     	cmp	w0, #0x0
  a69d6c: 54000101     	b.ne	0xa69d8c <Scr_GetFunction(char**, int*, int*, int*)+0x6e0>
  a69d70: b94013e0     	ldr	w0, [sp, #0x10]
  a69d74: b9400000     	ldr	w0, [x0]
  a69d78: 7100041f     	cmp	w0, #0x1
  a69d7c: 5400008c     	b.gt	0xa69d8c <Scr_GetFunction(char**, int*, int*, int*)+0x6e0>
  a69d80: b94013e0     	ldr	w0, [sp, #0x10]
  a69d84: 52800041     	mov	w1, #0x2                // =2
  a69d88: b9000001     	str	w1, [x0]
  a69d8c: b94027e0     	ldr	w0, [sp, #0x24]
  a69d90: 14000012     	b	0xa69dd8 <Scr_GetFunction(char**, int*, int*, int*)+0x72c>
  a69d94: b94033e0     	ldr	w0, [sp, #0x30]
  a69d98: 11006000     	add	w0, w0, #0x18
  a69d9c: b90033e0     	str	w0, [sp, #0x30]
  a69da0: b9402fe0     	ldr	w0, [sp, #0x2c]
  a69da4: 11000400     	add	w0, w0, #0x1
  a69da8: b9002fe0     	str	w0, [sp, #0x2c]
  a69dac: b94033e1     	ldr	w1, [sp, #0x30]
  a69db0: 528293e0     	mov	w0, #0x149f             // =5279
  a69db4: 6b00003f     	cmp	w1, w0
  a69db8: 54ffdac9     	b.ls	0xa69910 <Scr_GetFunction(char**, int*, int*, int*)+0x264>
  a69dbc: b94013e4     	ldr	w4, [sp, #0x10]
  a69dc0: b94017e3     	ldr	w3, [sp, #0x14]
  a69dc4: b9401be2     	ldr	w2, [sp, #0x18]
  a69dc8: b9401fe1     	ldr	w1, [sp, #0x1c]
  a69dcc: 52800000     	mov	w0, #0x0                // =0
  a69dd0: 97fa87de     	bl	0x90bd48 <Scr_PlutoGetFunction_NotRetail(int, char**, int*, int*, int*)>
  a69dd4: 2a0003e0     	mov	w0, w0
  a69dd8: a8c47bfd     	ldp	x29, x30, [sp], #0x40
  a69ddc: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

002e3744 <BG_GetAmmoInClip(playerState_s*, Weapon)>:
  2e3744: a9bd7bfd     	stp	x29, x30, [sp, #-0x30]!
  2e3748: 910003fd     	mov	x29, sp
  2e374c: b9001fe0     	str	w0, [sp, #0x1c]
  2e3750: b9001be1     	str	w1, [sp, #0x18]
  2e3754: b9401be0     	ldr	w0, [sp, #0x18]
  2e3758: 9400038a     	bl	0x2e4580 <BG_GetWeaponForAmmoClip(Weapon)>
  2e375c: b90023e0     	str	w0, [sp, #0x20]
  2e3760: b9002fff     	str	wzr, [sp, #0x2c]
  2e3764: b9401fe0     	ldr	w0, [sp, #0x1c]
  2e3768: 11092000     	add	w0, w0, #0x248
  2e376c: b9002be0     	str	w0, [sp, #0x28]
  2e3770: b9402be0     	ldr	w0, [sp, #0x28]
  2e3774: b9400001     	ldr	w1, [x0]
  2e3778: b94023e0     	ldr	w0, [sp, #0x20]
  2e377c: 6b00003f     	cmp	w1, w0
  2e3780: 54000121     	b.ne	0x2e37a4 <BG_GetAmmoInClip(playerState_s*, Weapon)+0x60>
  2e3784: b9401fe1     	ldr	w1, [sp, #0x1c]
  2e3788: b9402fe0     	ldr	w0, [sp, #0x2c]
  2e378c: 11042000     	add	w0, w0, #0x108
  2e3790: 531e7400     	lsl	w0, w0, #2
  2e3794: 93407c00     	sxtw	x0, w0
  2e3798: 8b000020     	add	x0, x1, x0
  2e379c: b9400800     	ldr	w0, [x0, #0x8]
  2e37a0: 1400000b     	b	0x2e37cc <BG_GetAmmoInClip(playerState_s*, Weapon)+0x88>
  2e37a4: b9402fe0     	ldr	w0, [sp, #0x2c]
  2e37a8: 11000400     	add	w0, w0, #0x1
  2e37ac: b9002fe0     	str	w0, [sp, #0x2c]
  2e37b0: b9402be0     	ldr	w0, [sp, #0x28]
  2e37b4: 11007000     	add	w0, w0, #0x1c
  2e37b8: b9002be0     	str	w0, [sp, #0x28]
  2e37bc: b9402fe0     	ldr	w0, [sp, #0x2c]
  2e37c0: 7100381f     	cmp	w0, #0xe
  2e37c4: 54fffd6d     	b.le	0x2e3770 <BG_GetAmmoInClip(playerState_s*, Weapon)+0x2c>
  2e37c8: 52800000     	mov	w0, #0x0                // =0
  2e37cc: a8c37bfd     	ldp	x29, x30, [sp], #0x30
  2e37d0: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

003894c8 <CScr_GetFunction(char**, int*, int*, int*)>:
  3894c8: a9bc7bfd     	stp	x29, x30, [sp, #-0x40]!
  3894cc: 910003fd     	mov	x29, sp
  3894d0: b9001fe0     	str	w0, [sp, #0x1c]
  3894d4: b9001be1     	str	w1, [sp, #0x18]
  3894d8: b90017e2     	str	w2, [sp, #0x14]
  3894dc: b90013e3     	str	w3, [sp, #0x10]
  3894e0: b9002fff     	str	wzr, [sp, #0x2c]
  3894e4: b90033ff     	str	wzr, [sp, #0x30]
  3894e8: b000abc1     	adrp	x1, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  3894ec: b94c4421     	ldr	w1, [x1, #0xc44]
  3894f0: b94033e0     	ldr	w0, [sp, #0x30]
  3894f4: 0b000020     	add	w0, w1, w0
  3894f8: 2a0003e0     	mov	w0, w0
  3894fc: b9400000     	ldr	w0, [x0]
  389500: b90037e0     	str	w0, [sp, #0x34]
  389504: b9401fe0     	ldr	w0, [sp, #0x1c]
  389508: b9400000     	ldr	w0, [x0]
  38950c: b9003fe0     	str	w0, [sp, #0x3c]
  389510: b9403fe0     	ldr	w0, [sp, #0x3c]
  389514: 39400000     	ldrb	w0, [x0]
  389518: 3900abe0     	strb	w0, [sp, #0x2a]
  38951c: b94037e0     	ldr	w0, [sp, #0x34]
  389520: 39400000     	ldrb	w0, [x0]
  389524: 3940abe1     	ldrb	w1, [sp, #0x2a]
  389528: 6b00003f     	cmp	w1, w0
  38952c: 1a9f27e0     	cset	w0, lo
  389530: 3900afe0     	strb	w0, [sp, #0x2b]
  389534: b94037e0     	ldr	w0, [sp, #0x34]
  389538: 39400000     	ldrb	w0, [x0]
  38953c: 3940abe1     	ldrb	w1, [sp, #0x2a]
  389540: 6b00003f     	cmp	w1, w0
  389544: 54000160     	b.eq	0x389570 <CScr_GetFunction(char**, int*, int*, int*)+0xa8>
  389548: d503201f     	nop
  38954c: 14000002     	b	0x389554 <CScr_GetFunction(char**, int*, int*, int*)+0x8c>
  389550: d503201f     	nop
  389554: 3940afe1     	ldrb	w1, [sp, #0x2b]
  389558: 3940afe0     	ldrb	w0, [sp, #0x2b]
  38955c: 0b000020     	add	w0, w1, w0
  389560: 52800021     	mov	w1, #0x1                // =1
  389564: 4b000020     	sub	w0, w1, w0
  389568: b9003be0     	str	w0, [sp, #0x38]
  38956c: 14000022     	b	0x3895f4 <CScr_GetFunction(char**, int*, int*, int*)+0x12c>
  389570: 3940abe0     	ldrb	w0, [sp, #0x2a]
  389574: 7100001f     	cmp	w0, #0x0
  389578: 540003a0     	b.eq	0x3895ec <CScr_GetFunction(char**, int*, int*, int*)+0x124>
  38957c: b9403fe0     	ldr	w0, [sp, #0x3c]
  389580: 39400400     	ldrb	w0, [x0, #0x1]
  389584: 3900abe0     	strb	w0, [sp, #0x2a]
  389588: b94037e0     	ldr	w0, [sp, #0x34]
  38958c: 11000400     	add	w0, w0, #0x1
  389590: 2a0003e0     	mov	w0, w0
  389594: 39400000     	ldrb	w0, [x0]
  389598: 3940abe1     	ldrb	w1, [sp, #0x2a]
  38959c: 6b00003f     	cmp	w1, w0
  3895a0: 1a9f27e0     	cset	w0, lo
  3895a4: 3900afe0     	strb	w0, [sp, #0x2b]
  3895a8: b94037e0     	ldr	w0, [sp, #0x34]
  3895ac: 11000400     	add	w0, w0, #0x1
  3895b0: 2a0003e0     	mov	w0, w0
  3895b4: 39400000     	ldrb	w0, [x0]
  3895b8: 3940abe1     	ldrb	w1, [sp, #0x2a]
  3895bc: 6b00003f     	cmp	w1, w0
  3895c0: 54fffc81     	b.ne	0x389550 <CScr_GetFunction(char**, int*, int*, int*)+0x88>
  3895c4: b9403fe0     	ldr	w0, [sp, #0x3c]
  3895c8: 11000800     	add	w0, w0, #0x2
  3895cc: b9003fe0     	str	w0, [sp, #0x3c]
  3895d0: b94037e0     	ldr	w0, [sp, #0x34]
  3895d4: 11000800     	add	w0, w0, #0x2
  3895d8: b90037e0     	str	w0, [sp, #0x34]
  3895dc: 3940abe0     	ldrb	w0, [sp, #0x2a]
  3895e0: 7100001f     	cmp	w0, #0x0
  3895e4: 54fff961     	b.ne	0x389510 <CScr_GetFunction(char**, int*, int*, int*)+0x48>
  3895e8: 14000002     	b	0x3895f0 <CScr_GetFunction(char**, int*, int*, int*)+0x128>
  3895ec: d503201f     	nop
  3895f0: b9003bff     	str	wzr, [sp, #0x38]
  3895f4: b9403be0     	ldr	w0, [sp, #0x38]
  3895f8: 7100001f     	cmp	w0, #0x0
  3895fc: 54000801     	b.ne	0x3896fc <CScr_GetFunction(char**, int*, int*, int*)+0x234>
  389600: b000abc2     	adrp	x2, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  389604: b94c4442     	ldr	w2, [x2, #0xc44]
  389608: b9402fe1     	ldr	w1, [sp, #0x2c]
  38960c: 2a0103e0     	mov	w0, w1
  389610: 531f7800     	lsl	w0, w0, #1
  389614: 0b010000     	add	w0, w0, w1
  389618: 531d7000     	lsl	w0, w0, #3
  38961c: 11004000     	add	w0, w0, #0x10
  389620: 93407c00     	sxtw	x0, w0
  389624: 8b000040     	add	x0, x2, x0
  389628: b9400400     	ldr	w0, [x0, #0x4]
  38962c: b9003be0     	str	w0, [sp, #0x38]
  389630: b000abc2     	adrp	x2, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  389634: b94c4442     	ldr	w2, [x2, #0xc44]
  389638: b9402fe1     	ldr	w1, [sp, #0x2c]
  38963c: 2a0103e0     	mov	w0, w1
  389640: 531f7800     	lsl	w0, w0, #1
  389644: 0b010000     	add	w0, w0, w1
  389648: 531d7000     	lsl	w0, w0, #3
  38964c: 93407c00     	sxtw	x0, w0
  389650: b8606841     	ldr	w1, [x2, x0]
  389654: b9401fe0     	ldr	w0, [sp, #0x1c]
  389658: b9000001     	str	w1, [x0]
  38965c: b9401be0     	ldr	w0, [sp, #0x18]
  389660: b9403be1     	ldr	w1, [sp, #0x38]
  389664: b9000001     	str	w1, [x0]
  389668: b000abc2     	adrp	x2, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  38966c: b94c4442     	ldr	w2, [x2, #0xc44]
  389670: b9402fe1     	ldr	w1, [sp, #0x2c]
  389674: 2a0103e0     	mov	w0, w1
  389678: 531f7800     	lsl	w0, w0, #1
  38967c: 0b010000     	add	w0, w0, w1
  389680: 531d7000     	lsl	w0, w0, #3
  389684: 93407c00     	sxtw	x0, w0
  389688: 8b000040     	add	x0, x2, x0
  38968c: b9400801     	ldr	w1, [x0, #0x8]
  389690: b94017e0     	ldr	w0, [sp, #0x14]
  389694: b9000001     	str	w1, [x0]
  389698: b000abc2     	adrp	x2, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  38969c: b94c4442     	ldr	w2, [x2, #0xc44]
  3896a0: b9402fe1     	ldr	w1, [sp, #0x2c]
  3896a4: 2a0103e0     	mov	w0, w1
  3896a8: 531f7800     	lsl	w0, w0, #1
  3896ac: 0b010000     	add	w0, w0, w1
  3896b0: 531d7000     	lsl	w0, w0, #3
  3896b4: 11004000     	add	w0, w0, #0x10
  3896b8: 93407c00     	sxtw	x0, w0
  3896bc: b8606840     	ldr	w0, [x2, x0]
  3896c0: b90027e0     	str	w0, [sp, #0x24]
  3896c4: b000abc2     	adrp	x2, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  3896c8: b94c4442     	ldr	w2, [x2, #0xc44]
  3896cc: b9402fe1     	ldr	w1, [sp, #0x2c]
  3896d0: 2a0103e0     	mov	w0, w1
  3896d4: 531f7800     	lsl	w0, w0, #1
  3896d8: 0b010000     	add	w0, w0, w1
  3896dc: 531d7000     	lsl	w0, w0, #3
  3896e0: 93407c00     	sxtw	x0, w0
  3896e4: 8b000040     	add	x0, x2, x0
  3896e8: b9400c01     	ldr	w1, [x0, #0xc]
  3896ec: b94013e0     	ldr	w0, [sp, #0x10]
  3896f0: b9000001     	str	w1, [x0]
  3896f4: b94027e0     	ldr	w0, [sp, #0x24]
  3896f8: 140000a2     	b	0x389980 <CScr_GetFunction(char**, int*, int*, int*)+0x4b8>
  3896fc: b94033e0     	ldr	w0, [sp, #0x30]
  389700: 11006000     	add	w0, w0, #0x18
  389704: b90033e0     	str	w0, [sp, #0x30]
  389708: b9402fe0     	ldr	w0, [sp, #0x2c]
  38970c: 11000400     	add	w0, w0, #0x1
  389710: b9002fe0     	str	w0, [sp, #0x2c]
  389714: b94033e1     	ldr	w1, [sp, #0x30]
  389718: 5282ede0     	mov	w0, #0x176f             // =5999
  38971c: 6b00003f     	cmp	w1, w0
  389720: 54ffee49     	b.ls	0x3894e8 <CScr_GetFunction(char**, int*, int*, int*)+0x20>
  389724: b9002fff     	str	wzr, [sp, #0x2c]
  389728: b90033ff     	str	wzr, [sp, #0x30]
  38972c: 9000abe1     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  389730: b9474021     	ldr	w1, [x1, #0x740]
  389734: b94033e0     	ldr	w0, [sp, #0x30]
  389738: 0b000020     	add	w0, w1, w0
  38973c: 2a0003e0     	mov	w0, w0
  389740: b9400000     	ldr	w0, [x0]
  389744: b90037e0     	str	w0, [sp, #0x34]
  389748: b9401fe0     	ldr	w0, [sp, #0x1c]
  38974c: b9400000     	ldr	w0, [x0]
  389750: b9003fe0     	str	w0, [sp, #0x3c]
  389754: b9403fe0     	ldr	w0, [sp, #0x3c]
  389758: 39400000     	ldrb	w0, [x0]
  38975c: 3900abe0     	strb	w0, [sp, #0x2a]
  389760: b94037e0     	ldr	w0, [sp, #0x34]
  389764: 39400000     	ldrb	w0, [x0]
  389768: 3940abe1     	ldrb	w1, [sp, #0x2a]
  38976c: 6b00003f     	cmp	w1, w0
  389770: 1a9f27e0     	cset	w0, lo
  389774: 3900afe0     	strb	w0, [sp, #0x2b]
  389778: b94037e0     	ldr	w0, [sp, #0x34]
  38977c: 39400000     	ldrb	w0, [x0]
  389780: 3940abe1     	ldrb	w1, [sp, #0x2a]
  389784: 6b00003f     	cmp	w1, w0
  389788: 54000160     	b.eq	0x3897b4 <CScr_GetFunction(char**, int*, int*, int*)+0x2ec>
  38978c: d503201f     	nop
  389790: 14000002     	b	0x389798 <CScr_GetFunction(char**, int*, int*, int*)+0x2d0>
  389794: d503201f     	nop
  389798: 3940afe1     	ldrb	w1, [sp, #0x2b]
  38979c: 3940afe0     	ldrb	w0, [sp, #0x2b]
  3897a0: 0b000020     	add	w0, w1, w0
  3897a4: 52800021     	mov	w1, #0x1                // =1
  3897a8: 4b000020     	sub	w0, w1, w0
  3897ac: b9003be0     	str	w0, [sp, #0x38]
  3897b0: 14000022     	b	0x389838 <CScr_GetFunction(char**, int*, int*, int*)+0x370>
  3897b4: 3940abe0     	ldrb	w0, [sp, #0x2a]
  3897b8: 7100001f     	cmp	w0, #0x0
  3897bc: 540003a0     	b.eq	0x389830 <CScr_GetFunction(char**, int*, int*, int*)+0x368>
  3897c0: b9403fe0     	ldr	w0, [sp, #0x3c]
  3897c4: 39400400     	ldrb	w0, [x0, #0x1]
  3897c8: 3900abe0     	strb	w0, [sp, #0x2a]
  3897cc: b94037e0     	ldr	w0, [sp, #0x34]
  3897d0: 11000400     	add	w0, w0, #0x1
  3897d4: 2a0003e0     	mov	w0, w0
  3897d8: 39400000     	ldrb	w0, [x0]
  3897dc: 3940abe1     	ldrb	w1, [sp, #0x2a]
  3897e0: 6b00003f     	cmp	w1, w0
  3897e4: 1a9f27e0     	cset	w0, lo
  3897e8: 3900afe0     	strb	w0, [sp, #0x2b]
  3897ec: b94037e0     	ldr	w0, [sp, #0x34]
  3897f0: 11000400     	add	w0, w0, #0x1
  3897f4: 2a0003e0     	mov	w0, w0
  3897f8: 39400000     	ldrb	w0, [x0]
  3897fc: 3940abe1     	ldrb	w1, [sp, #0x2a]
  389800: 6b00003f     	cmp	w1, w0
  389804: 54fffc81     	b.ne	0x389794 <CScr_GetFunction(char**, int*, int*, int*)+0x2cc>
  389808: b9403fe0     	ldr	w0, [sp, #0x3c]
  38980c: 11000800     	add	w0, w0, #0x2
  389810: b9003fe0     	str	w0, [sp, #0x3c]
  389814: b94037e0     	ldr	w0, [sp, #0x34]
  389818: 11000800     	add	w0, w0, #0x2
  38981c: b90037e0     	str	w0, [sp, #0x34]
  389820: 3940abe0     	ldrb	w0, [sp, #0x2a]
  389824: 7100001f     	cmp	w0, #0x0
  389828: 54fff961     	b.ne	0x389754 <CScr_GetFunction(char**, int*, int*, int*)+0x28c>
  38982c: 14000002     	b	0x389834 <CScr_GetFunction(char**, int*, int*, int*)+0x36c>
  389830: d503201f     	nop
  389834: b9003bff     	str	wzr, [sp, #0x38]
  389838: b9403be0     	ldr	w0, [sp, #0x38]
  38983c: 7100001f     	cmp	w0, #0x0
  389840: 54000801     	b.ne	0x389940 <CScr_GetFunction(char**, int*, int*, int*)+0x478>
  389844: 9000abe2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  389848: b9474042     	ldr	w2, [x2, #0x740]
  38984c: b9402fe1     	ldr	w1, [sp, #0x2c]
  389850: 2a0103e0     	mov	w0, w1
  389854: 531f7800     	lsl	w0, w0, #1
  389858: 0b010000     	add	w0, w0, w1
  38985c: 531d7000     	lsl	w0, w0, #3
  389860: 11004000     	add	w0, w0, #0x10
  389864: 93407c00     	sxtw	x0, w0
  389868: 8b000040     	add	x0, x2, x0
  38986c: b9400400     	ldr	w0, [x0, #0x4]
  389870: b9003be0     	str	w0, [sp, #0x38]
  389874: 9000abe2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  389878: b9474042     	ldr	w2, [x2, #0x740]
  38987c: b9402fe1     	ldr	w1, [sp, #0x2c]
  389880: 2a0103e0     	mov	w0, w1
  389884: 531f7800     	lsl	w0, w0, #1
  389888: 0b010000     	add	w0, w0, w1
  38988c: 531d7000     	lsl	w0, w0, #3
  389890: 93407c00     	sxtw	x0, w0
  389894: b8606841     	ldr	w1, [x2, x0]
  389898: b9401fe0     	ldr	w0, [sp, #0x1c]
  38989c: b9000001     	str	w1, [x0]
  3898a0: b9401be0     	ldr	w0, [sp, #0x18]
  3898a4: b9403be1     	ldr	w1, [sp, #0x38]
  3898a8: b9000001     	str	w1, [x0]
  3898ac: 9000abe2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  3898b0: b9474042     	ldr	w2, [x2, #0x740]
  3898b4: b9402fe1     	ldr	w1, [sp, #0x2c]
  3898b8: 2a0103e0     	mov	w0, w1
  3898bc: 531f7800     	lsl	w0, w0, #1
  3898c0: 0b010000     	add	w0, w0, w1
  3898c4: 531d7000     	lsl	w0, w0, #3
  3898c8: 93407c00     	sxtw	x0, w0
  3898cc: 8b000040     	add	x0, x2, x0
  3898d0: b9400801     	ldr	w1, [x0, #0x8]
  3898d4: b94017e0     	ldr	w0, [sp, #0x14]
  3898d8: b9000001     	str	w1, [x0]
  3898dc: 9000abe2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  3898e0: b9474042     	ldr	w2, [x2, #0x740]
  3898e4: b9402fe1     	ldr	w1, [sp, #0x2c]
  3898e8: 2a0103e0     	mov	w0, w1
  3898ec: 531f7800     	lsl	w0, w0, #1
  3898f0: 0b010000     	add	w0, w0, w1
  3898f4: 531d7000     	lsl	w0, w0, #3
  3898f8: 11004000     	add	w0, w0, #0x10
  3898fc: 93407c00     	sxtw	x0, w0
  389900: b8606840     	ldr	w0, [x2, x0]
  389904: b90027e0     	str	w0, [sp, #0x24]
  389908: 9000abe2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  38990c: b9474042     	ldr	w2, [x2, #0x740]
  389910: b9402fe1     	ldr	w1, [sp, #0x2c]
  389914: 2a0103e0     	mov	w0, w1
  389918: 531f7800     	lsl	w0, w0, #1
  38991c: 0b010000     	add	w0, w0, w1
  389920: 531d7000     	lsl	w0, w0, #3
  389924: 93407c00     	sxtw	x0, w0
  389928: 8b000040     	add	x0, x2, x0
  38992c: b9400c01     	ldr	w1, [x0, #0xc]
  389930: b94013e0     	ldr	w0, [sp, #0x10]
  389934: b9000001     	str	w1, [x0]
  389938: b94027e0     	ldr	w0, [sp, #0x24]
  38993c: 14000011     	b	0x389980 <CScr_GetFunction(char**, int*, int*, int*)+0x4b8>
  389940: b94033e0     	ldr	w0, [sp, #0x30]
  389944: 11006000     	add	w0, w0, #0x18
  389948: b90033e0     	str	w0, [sp, #0x30]
  38994c: b9402fe0     	ldr	w0, [sp, #0x2c]
  389950: 11000400     	add	w0, w0, #0x1
  389954: b9002fe0     	str	w0, [sp, #0x2c]
  389958: b94033e0     	ldr	w0, [sp, #0x30]
  38995c: 71221c1f     	cmp	w0, #0x887
  389960: 54ffee69     	b.ls	0x38972c <CScr_GetFunction(char**, int*, int*, int*)+0x264>
  389964: b94013e4     	ldr	w4, [sp, #0x10]
  389968: b94017e3     	ldr	w3, [sp, #0x14]
  38996c: b9401be2     	ldr	w2, [sp, #0x18]
  389970: b9401fe1     	ldr	w1, [sp, #0x1c]
  389974: 52800020     	mov	w0, #0x1                // =1
  389978: 941608f4     	bl	0x90bd48 <Scr_PlutoGetFunction_NotRetail(int, char**, int*, int*, int*)>
  38997c: 2a0003e0     	mov	w0, w0
  389980: a8c47bfd     	ldp	x29, x30, [sp], #0x40
  389984: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

009a95e4 <Dvar_AddCommands()>:
  9a95e4: a9bf7bfd     	stp	x29, x30, [sp, #-0x10]!
  9a95e8: 910003fd     	mov	x29, sp
  9a95ec: d0007ae2     	adrp	x2, 0x1907000 <_GLOBAL_OFFSET_TABLE_+0xaa98>
  9a95f0: b94b3842     	ldr	w2, [x2, #0xb38]
  9a95f4: d0000000     	adrp	x0, 0x9ab000 <Dvar_ToggleSimple(dvar_t*)+0x114>
  9a95f8: 110dd001     	add	w1, w0, #0x374
  9a95fc: f00041a0     	adrp	x0, 0x11e0000 <NAN+0x30>
  9a9600: 11046000     	add	w0, w0, #0x118
  9a9604: 97fffec5     	bl	0x9a9118 <Cmd_AddCommandInternal(char*, void (*)(), cmd_function_s*)>
  9a9608: d0007ac2     	adrp	x2, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  9a960c: b94f4842     	ldr	w2, [x2, #0xf48]
  9a9610: d0000000     	adrp	x0, 0x9ab000 <Dvar_ToggleSimple(dvar_t*)+0x114>
  9a9614: 110e3001     	add	w1, w0, #0x38c
  9a9618: f00041a0     	adrp	x0, 0x11e0000 <NAN+0x30>
  9a961c: 11048000     	add	w0, w0, #0x120
  9a9620: 97fffebe     	bl	0x9a9118 <Cmd_AddCommandInternal(char*, void (*)(), cmd_function_s*)>
  9a9624: 90007ac2     	adrp	x2, 0x1901000 <_GLOBAL_OFFSET_TABLE_+0x4a98>
  9a9628: b94f0442     	ldr	w2, [x2, #0xf04]
  9a962c: b0000000     	adrp	x0, 0x9aa000 <Dvar_InfoString(unsigned int, int)+0x724>
  9a9630: 11192001     	add	w1, w0, #0x648
  9a9634: f00041a0     	adrp	x0, 0x11e0000 <NAN+0x30>
  9a9638: 1104a000     	add	w0, w0, #0x128
  9a963c: 97fffeb7     	bl	0x9a9118 <Cmd_AddCommandInternal(char*, void (*)(), cmd_function_s*)>
  9a9640: b0007ac2     	adrp	x2, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  9a9644: b94da042     	ldr	w2, [x2, #0xda0]
  9a9648: b0000000     	adrp	x0, 0x9aa000 <Dvar_InfoString(unsigned int, int)+0x724>
  9a964c: 111c2001     	add	w1, w0, #0x708
  9a9650: f00041a0     	adrp	x0, 0x11e0000 <NAN+0x30>
  9a9654: 1104c000     	add	w0, w0, #0x130
  9a9658: 97fffeb0     	bl	0x9a9118 <Cmd_AddCommandInternal(char*, void (*)(), cmd_function_s*)>
  9a965c: d0007aa2     	adrp	x2, 0x18ff000 <_GLOBAL_OFFSET_TABLE_+0x2a98>
  9a9660: b948b842     	ldr	w2, [x2, #0x8b8]
  9a9664: b0000000     	adrp	x0, 0x9aa000 <Dvar_InfoString(unsigned int, int)+0x724>
  9a9668: 111e8001     	add	w1, w0, #0x7a0
  9a966c: f00041a0     	adrp	x0, 0x11e0000 <NAN+0x30>
  9a9670: 1104e000     	add	w0, w0, #0x138
  9a9674: 97fffea9     	bl	0x9a9118 <Cmd_AddCommandInternal(char*, void (*)(), cmd_function_s*)>
  9a9678: b0007aa2     	adrp	x2, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  9a967c: b9439c42     	ldr	w2, [x2, #0x39c]
  9a9680: b0000000     	adrp	x0, 0x9aa000 <Dvar_InfoString(unsigned int, int)+0x724>
  9a9684: 11174001     	add	w1, w0, #0x5d0
  9a9688: f00041a0     	adrp	x0, 0x11e0000 <NAN+0x30>
  9a968c: 11052000     	add	w0, w0, #0x148
  9a9690: 97fffea2     	bl	0x9a9118 <Cmd_AddCommandInternal(char*, void (*)(), cmd_function_s*)>
  9a9694: 90007ae2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  9a9698: b9499c42     	ldr	w2, [x2, #0x99c]
  9a969c: b0000000     	adrp	x0, 0x9aa000 <Dvar_InfoString(unsigned int, int)+0x724>
  9a96a0: 11147001     	add	w1, w0, #0x51c
  9a96a4: f00041a0     	adrp	x0, 0x11e0000 <NAN+0x30>
  9a96a8: 11054000     	add	w0, w0, #0x150
  9a96ac: 97fffe9b     	bl	0x9a9118 <Cmd_AddCommandInternal(char*, void (*)(), cmd_function_s*)>
  9a96b0: b0007ac2     	adrp	x2, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  9a96b4: b94c8c42     	ldr	w2, [x2, #0xc8c]
  9a96b8: 90000000     	adrp	x0, 0x9a9000 <std___Median_dvar_t_const__ptr__ptr_bool____cdecl_ptr__dvar_t_const__ptr_dvar_t_const__ptr__(dvar_t**, dvar_t**, dvar_t**, void*)+0x128>
  9a96bc: 11221001     	add	w1, w0, #0x884
  9a96c0: f00041a0     	adrp	x0, 0x11e0000 <NAN+0x30>
  9a96c4: 11058000     	add	w0, w0, #0x160
  9a96c8: 97fffe94     	bl	0x9a9118 <Cmd_AddCommandInternal(char*, void (*)(), cmd_function_s*)>
  9a96cc: b0007ae2     	adrp	x2, 0x1906000 <_GLOBAL_OFFSET_TABLE_+0x9a98>
  9a96d0: b9476042     	ldr	w2, [x2, #0x760]
  9a96d4: 90000000     	adrp	x0, 0x9a9000 <std___Median_dvar_t_const__ptr__ptr_bool____cdecl_ptr__dvar_t_const__ptr_dvar_t_const__ptr__(dvar_t**, dvar_t**, dvar_t**, void*)+0x128>
  9a96d8: 11154001     	add	w1, w0, #0x550
  9a96dc: f00041a0     	adrp	x0, 0x11e0000 <NAN+0x30>
  9a96e0: 1105c000     	add	w0, w0, #0x170
  9a96e4: 97fffe8d     	bl	0x9a9118 <Cmd_AddCommandInternal(char*, void (*)(), cmd_function_s*)>
  9a96e8: b0007ac2     	adrp	x2, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  9a96ec: b9469442     	ldr	w2, [x2, #0x694]
  9a96f0: 90000000     	adrp	x0, 0x9a9000 <std___Median_dvar_t_const__ptr__ptr_bool____cdecl_ptr__dvar_t_const__ptr_dvar_t_const__ptr__(dvar_t**, dvar_t**, dvar_t**, void*)+0x128>
  9a96f4: 11175001     	add	w1, w0, #0x5d4
  9a96f8: f00041a0     	adrp	x0, 0x11e0000 <NAN+0x30>
  9a96fc: 11062000     	add	w0, w0, #0x188
  9a9700: 97fffe86     	bl	0x9a9118 <Cmd_AddCommandInternal(char*, void (*)(), cmd_function_s*)>
  9a9704: 90007ac2     	adrp	x2, 0x1901000 <_GLOBAL_OFFSET_TABLE_+0x4a98>
  9a9708: b940d442     	ldr	w2, [x2, #0xd4]
  9a970c: 90000000     	adrp	x0, 0x9a9000 <std___Median_dvar_t_const__ptr__ptr_bool____cdecl_ptr__dvar_t_const__ptr_dvar_t_const__ptr__(dvar_t**, dvar_t**, dvar_t**, void*)+0x128>
  9a9710: 11177001     	add	w1, w0, #0x5dc
  9a9714: f00041a0     	adrp	x0, 0x11e0000 <NAN+0x30>
  9a9718: 11066000     	add	w0, w0, #0x198
  9a971c: 97fffe7f     	bl	0x9a9118 <Cmd_AddCommandInternal(char*, void (*)(), cmd_function_s*)>
  9a9720: d503201f     	nop
  9a9724: a8c17bfd     	ldp	x29, x30, [sp], #0x10
  9a9728: d65f03c0     	ret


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

00a14118 <Player_GetMethod(char**, int*, int*)>:
  a14118: d10103ff     	sub	sp, sp, #0x40
  a1411c: b9000fe0     	str	w0, [sp, #0xc]
  a14120: b9000be1     	str	w1, [sp, #0x8]
  a14124: b90007e2     	str	w2, [sp, #0x4]
  a14128: b9002fff     	str	wzr, [sp, #0x2c]
  a1412c: b90033ff     	str	wzr, [sp, #0x30]
  a14130: f0007741     	adrp	x1, 0x18ff000 <_GLOBAL_OFFSET_TABLE_+0x2a98>
  a14134: b94d7021     	ldr	w1, [x1, #0xd70]
  a14138: b94033e0     	ldr	w0, [sp, #0x30]
  a1413c: 0b000020     	add	w0, w1, w0
  a14140: 2a0003e0     	mov	w0, w0
  a14144: b9400000     	ldr	w0, [x0]
  a14148: b90037e0     	str	w0, [sp, #0x34]
  a1414c: b9400fe0     	ldr	w0, [sp, #0xc]
  a14150: b9400000     	ldr	w0, [x0]
  a14154: b9003fe0     	str	w0, [sp, #0x3c]
  a14158: b9403fe0     	ldr	w0, [sp, #0x3c]
  a1415c: 39400000     	ldrb	w0, [x0]
  a14160: 39008fe0     	strb	w0, [sp, #0x23]
  a14164: b94037e0     	ldr	w0, [sp, #0x34]
  a14168: 39400000     	ldrb	w0, [x0]
  a1416c: 39408fe1     	ldrb	w1, [sp, #0x23]
  a14170: 6b00003f     	cmp	w1, w0
  a14174: 1a9f27e0     	cset	w0, lo
  a14178: 3900afe0     	strb	w0, [sp, #0x2b]
  a1417c: b94037e0     	ldr	w0, [sp, #0x34]
  a14180: 39400000     	ldrb	w0, [x0]
  a14184: 39408fe1     	ldrb	w1, [sp, #0x23]
  a14188: 6b00003f     	cmp	w1, w0
  a1418c: 54000160     	b.eq	0xa141b8 <Player_GetMethod(char**, int*, int*)+0xa0>
  a14190: d503201f     	nop
  a14194: 14000002     	b	0xa1419c <Player_GetMethod(char**, int*, int*)+0x84>
  a14198: d503201f     	nop
  a1419c: 3940afe1     	ldrb	w1, [sp, #0x2b]
  a141a0: 3940afe0     	ldrb	w0, [sp, #0x2b]
  a141a4: 0b000020     	add	w0, w1, w0
  a141a8: 52800021     	mov	w1, #0x1                // =1
  a141ac: 4b000020     	sub	w0, w1, w0
  a141b0: b9003be0     	str	w0, [sp, #0x38]
  a141b4: 14000022     	b	0xa1423c <Player_GetMethod(char**, int*, int*)+0x124>
  a141b8: 39408fe0     	ldrb	w0, [sp, #0x23]
  a141bc: 7100001f     	cmp	w0, #0x0
  a141c0: 540003a0     	b.eq	0xa14234 <Player_GetMethod(char**, int*, int*)+0x11c>
  a141c4: b9403fe0     	ldr	w0, [sp, #0x3c]
  a141c8: 39400400     	ldrb	w0, [x0, #0x1]
  a141cc: 39008fe0     	strb	w0, [sp, #0x23]
  a141d0: b94037e0     	ldr	w0, [sp, #0x34]
  a141d4: 11000400     	add	w0, w0, #0x1
  a141d8: 2a0003e0     	mov	w0, w0
  a141dc: 39400000     	ldrb	w0, [x0]
  a141e0: 39408fe1     	ldrb	w1, [sp, #0x23]
  a141e4: 6b00003f     	cmp	w1, w0
  a141e8: 1a9f27e0     	cset	w0, lo
  a141ec: 3900afe0     	strb	w0, [sp, #0x2b]
  a141f0: b94037e0     	ldr	w0, [sp, #0x34]
  a141f4: 11000400     	add	w0, w0, #0x1
  a141f8: 2a0003e0     	mov	w0, w0
  a141fc: 39400000     	ldrb	w0, [x0]
  a14200: 39408fe1     	ldrb	w1, [sp, #0x23]
  a14204: 6b00003f     	cmp	w1, w0
  a14208: 54fffc81     	b.ne	0xa14198 <Player_GetMethod(char**, int*, int*)+0x80>
  a1420c: b9403fe0     	ldr	w0, [sp, #0x3c]
  a14210: 11000800     	add	w0, w0, #0x2
  a14214: b9003fe0     	str	w0, [sp, #0x3c]
  a14218: b94037e0     	ldr	w0, [sp, #0x34]
  a1421c: 11000800     	add	w0, w0, #0x2
  a14220: b90037e0     	str	w0, [sp, #0x34]
  a14224: 39408fe0     	ldrb	w0, [sp, #0x23]
  a14228: 7100001f     	cmp	w0, #0x0
  a1422c: 54fff961     	b.ne	0xa14158 <Player_GetMethod(char**, int*, int*)+0x40>
  a14230: 14000002     	b	0xa14238 <Player_GetMethod(char**, int*, int*)+0x120>
  a14234: d503201f     	nop
  a14238: b9003bff     	str	wzr, [sp, #0x38]
  a1423c: b9403be0     	ldr	w0, [sp, #0x38]
  a14240: 7100001f     	cmp	w0, #0x0
  a14244: 54000661     	b.ne	0xa14310 <Player_GetMethod(char**, int*, int*)+0x1f8>
  a14248: f0007742     	adrp	x2, 0x18ff000 <_GLOBAL_OFFSET_TABLE_+0x2a98>
  a1424c: b94d7042     	ldr	w2, [x2, #0xd70]
  a14250: b9402fe1     	ldr	w1, [sp, #0x2c]
  a14254: 2a0103e0     	mov	w0, w1
  a14258: 531f7800     	lsl	w0, w0, #1
  a1425c: 0b010000     	add	w0, w0, w1
  a14260: 531d7000     	lsl	w0, w0, #3
  a14264: 93407c00     	sxtw	x0, w0
  a14268: 8b000040     	add	x0, x2, x0
  a1426c: b9400800     	ldr	w0, [x0, #0x8]
  a14270: b9003be0     	str	w0, [sp, #0x38]
  a14274: f0007742     	adrp	x2, 0x18ff000 <_GLOBAL_OFFSET_TABLE_+0x2a98>
  a14278: b94d7042     	ldr	w2, [x2, #0xd70]
  a1427c: b9402fe1     	ldr	w1, [sp, #0x2c]
  a14280: 2a0103e0     	mov	w0, w1
  a14284: 531f7800     	lsl	w0, w0, #1
  a14288: 0b010000     	add	w0, w0, w1
  a1428c: 531d7000     	lsl	w0, w0, #3
  a14290: 93407c00     	sxtw	x0, w0
  a14294: b8606841     	ldr	w1, [x2, x0]
  a14298: b9400fe0     	ldr	w0, [sp, #0xc]
  a1429c: b9000001     	str	w1, [x0]
  a142a0: b9400be0     	ldr	w0, [sp, #0x8]
  a142a4: b9403be1     	ldr	w1, [sp, #0x38]
  a142a8: b9000001     	str	w1, [x0]
  a142ac: f0007742     	adrp	x2, 0x18ff000 <_GLOBAL_OFFSET_TABLE_+0x2a98>
  a142b0: b94d7042     	ldr	w2, [x2, #0xd70]
  a142b4: b9402fe1     	ldr	w1, [sp, #0x2c]
  a142b8: 2a0103e0     	mov	w0, w1
  a142bc: 531f7800     	lsl	w0, w0, #1
  a142c0: 0b010000     	add	w0, w0, w1
  a142c4: 531d7000     	lsl	w0, w0, #3
  a142c8: 11004000     	add	w0, w0, #0x10
  a142cc: 93407c00     	sxtw	x0, w0
  a142d0: b8606840     	ldr	w0, [x2, x0]
  a142d4: b90017e0     	str	w0, [sp, #0x14]
  a142d8: f0007742     	adrp	x2, 0x18ff000 <_GLOBAL_OFFSET_TABLE_+0x2a98>
  a142dc: b94d7042     	ldr	w2, [x2, #0xd70]
  a142e0: b9402fe1     	ldr	w1, [sp, #0x2c]
  a142e4: 2a0103e0     	mov	w0, w1
  a142e8: 531f7800     	lsl	w0, w0, #1
  a142ec: 0b010000     	add	w0, w0, w1
  a142f0: 531d7000     	lsl	w0, w0, #3
  a142f4: 93407c00     	sxtw	x0, w0
  a142f8: 8b000040     	add	x0, x2, x0
  a142fc: b9400c01     	ldr	w1, [x0, #0xc]
  a14300: b94007e0     	ldr	w0, [sp, #0x4]
  a14304: b9000001     	str	w1, [x0]
  a14308: b94017e0     	ldr	w0, [sp, #0x14]
  a1430c: 14000047     	b	0xa14428 <Player_GetMethod(char**, int*, int*)+0x310>
  a14310: b94033e0     	ldr	w0, [sp, #0x30]
  a14314: 11006000     	add	w0, w0, #0x18
  a14318: b90033e0     	str	w0, [sp, #0x30]
  a1431c: b9402fe0     	ldr	w0, [sp, #0x2c]
  a14320: 11000400     	add	w0, w0, #0x1
  a14324: b9002fe0     	str	w0, [sp, #0x2c]
  a14328: b94033e1     	ldr	w1, [sp, #0x30]
  a1432c: 528341e0     	mov	w0, #0x1a0f             // =6671
  a14330: 6b00003f     	cmp	w1, w0
  a14334: 54ffefe9     	b.ls	0xa14130 <Player_GetMethod(char**, int*, int*)+0x18>
  a14338: b9400fe0     	ldr	w0, [sp, #0xc]
  a1433c: 7100001f     	cmp	w0, #0x0
  a14340: 54000720     	b.eq	0xa14424 <Player_GetMethod(char**, int*, int*)+0x30c>
  a14344: b9400fe0     	ldr	w0, [sp, #0xc]
  a14348: b9400000     	ldr	w0, [x0]
  a1434c: f100001f     	cmp	x0, #0x0
  a14350: 540006a0     	b.eq	0xa14424 <Player_GetMethod(char**, int*, int*)+0x30c>
  a14354: d0003ea0     	adrp	x0, 0x11ea000 <NAN+0x440>
  a14358: 1112e000     	add	w0, w0, #0x4b8
  a1435c: b9001fe0     	str	w0, [sp, #0x1c]
  a14360: b9400fe0     	ldr	w0, [sp, #0xc]
  a14364: b9400000     	ldr	w0, [x0]
  a14368: b9001be0     	str	w0, [sp, #0x18]
  a1436c: b90027ff     	str	wzr, [sp, #0x24]
  a14370: 14000004     	b	0xa14380 <Player_GetMethod(char**, int*, int*)+0x268>
  a14374: b94027e0     	ldr	w0, [sp, #0x24]
  a14378: 11000400     	add	w0, w0, #0x1
  a1437c: b90027e0     	str	w0, [sp, #0x24]
  a14380: b94027e0     	ldr	w0, [sp, #0x24]
  a14384: b9401fe1     	ldr	w1, [sp, #0x1c]
  a14388: 0b000020     	add	w0, w1, w0
  a1438c: 2a0003e0     	mov	w0, w0
  a14390: 39c00000     	ldrsb	w0, [x0]
  a14394: 7100001f     	cmp	w0, #0x0
  a14398: 540001a0     	b.eq	0xa143cc <Player_GetMethod(char**, int*, int*)+0x2b4>
  a1439c: b94027e0     	ldr	w0, [sp, #0x24]
  a143a0: b9401be1     	ldr	w1, [sp, #0x18]
  a143a4: 0b000020     	add	w0, w1, w0
  a143a8: 2a0003e0     	mov	w0, w0
  a143ac: 39c00001     	ldrsb	w1, [x0]
  a143b0: b94027e0     	ldr	w0, [sp, #0x24]
  a143b4: b9401fe2     	ldr	w2, [sp, #0x1c]
  a143b8: 0b000040     	add	w0, w2, w0
  a143bc: 2a0003e0     	mov	w0, w0
  a143c0: 39c00000     	ldrsb	w0, [x0]
  a143c4: 6b00003f     	cmp	w1, w0
  a143c8: 54fffd60     	b.eq	0xa14374 <Player_GetMethod(char**, int*, int*)+0x25c>
  a143cc: b94027e0     	ldr	w0, [sp, #0x24]
  a143d0: b9401fe1     	ldr	w1, [sp, #0x1c]
  a143d4: 0b000020     	add	w0, w1, w0
  a143d8: 2a0003e0     	mov	w0, w0
  a143dc: 39c00000     	ldrsb	w0, [x0]
  a143e0: 7100001f     	cmp	w0, #0x0
  a143e4: 54000201     	b.ne	0xa14424 <Player_GetMethod(char**, int*, int*)+0x30c>
  a143e8: b94027e0     	ldr	w0, [sp, #0x24]
  a143ec: b9401be1     	ldr	w1, [sp, #0x18]
  a143f0: 0b000020     	add	w0, w1, w0
  a143f4: 2a0003e0     	mov	w0, w0
  a143f8: 39c00000     	ldrsb	w0, [x0]
  a143fc: 7100001f     	cmp	w0, #0x0
  a14400: 54000121     	b.ne	0xa14424 <Player_GetMethod(char**, int*, int*)+0x30c>
  a14404: b9400be0     	ldr	w0, [sp, #0x8]
  a14408: b900001f     	str	wzr, [x0]
  a1440c: b94007e0     	ldr	w0, [sp, #0x4]
  a14410: b900001f     	str	wzr, [x0]
  a14414: 90000000     	adrp	x0, 0xa14000 <LastStandPossible(gentity_t*)+0x1c8>
  a14418: 1103d000     	add	w0, w0, #0xf4
  a1441c: 2a0003e0     	mov	w0, w0
  a14420: 14000002     	b	0xa14428 <Player_GetMethod(char**, int*, int*)+0x310>
  a14424: d2800000     	mov	x0, #0x0                // =0
  a14428: 910103ff     	add	sp, sp, #0x40
  a1442c: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

004d0928 <Scr_GetDvarFloat(int, VariableValue*)>:
  4d0928: a9bb7bfd     	stp	x29, x30, [sp, #-0x50]!
  4d092c: 910003fd     	mov	x29, sp
  4d0930: b9001fe0     	str	w0, [sp, #0x1c]
  4d0934: b9001be1     	str	w1, [sp, #0x18]
  4d0938: b9401be0     	ldr	w0, [sp, #0x18]
  4d093c: b9003fe0     	str	w0, [sp, #0x3c]
  4d0940: b9401be0     	ldr	w0, [sp, #0x18]
  4d0944: b9400000     	ldr	w0, [x0]
  4d0948: b9003be0     	str	w0, [sp, #0x38]
  4d094c: b9403be0     	ldr	w0, [sp, #0x38]
  4d0950: 71001c1f     	cmp	w0, #0x7
  4d0954: 54000920     	b.eq	0x4d0a78 <Scr_GetDvarFloat(int, VariableValue*)+0x150>
  4d0958: b9403be0     	ldr	w0, [sp, #0x38]
  4d095c: 7100141f     	cmp	w0, #0x5
  4d0960: 540003a0     	b.eq	0x4d09d4 <Scr_GetDvarFloat(int, VariableValue*)+0xac>
  4d0964: b9403be0     	ldr	w0, [sp, #0x38]
  4d0968: 7100081f     	cmp	w0, #0x2
  4d096c: 54000340     	b.eq	0x4d09d4 <Scr_GetDvarFloat(int, VariableValue*)+0xac>
  4d0970: f000a181     	adrp	x1, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  4d0974: b9437421     	ldr	w1, [x1, #0x374]
  4d0978: b9403be0     	ldr	w0, [sp, #0x38]
  4d097c: 531e7400     	lsl	w0, w0, #2
  4d0980: 93407c00     	sxtw	x0, w0
  4d0984: b8606820     	ldr	w0, [x1, x0]
  4d0988: 2a0003e1     	mov	w1, w0
  4d098c: d00066a0     	adrp	x0, 0x11a6000 <NAN+0x3e8>
  4d0990: 113c8000     	add	w0, w0, #0xf20
  4d0994: 94285515     	bl	0xee5de8 <va(char*, ...)>
  4d0998: b9004fe0     	str	w0, [sp, #0x4c]
  4d099c: b9404fe1     	ldr	w1, [sp, #0x4c]
  4d09a0: b9401fe0     	ldr	w0, [sp, #0x1c]
  4d09a4: 94002a08     	bl	0x4db1c4 <Scr_SetErrorMessage(int, char*)>
  4d09a8: b000a1a1     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  4d09ac: b94c0c21     	ldr	w1, [x1, #0xc0c]
  4d09b0: b9401fe2     	ldr	w2, [sp, #0x1c]
  4d09b4: 52885500     	mov	w0, #0x42a8             // =17064
  4d09b8: 1b007c40     	mul	w0, w2, w0
  4d09bc: 11004000     	add	w0, w0, #0x10
  4d09c0: 93407c00     	sxtw	x0, w0
  4d09c4: 8b000020     	add	x0, x1, x0
  4d09c8: 3900181f     	strb	wzr, [x0, #0x6]
  4d09cc: b9401fe0     	ldr	w0, [sp, #0x1c]
  4d09d0: 97fff588     	bl	0x4cdff0 <Scr_ErrorInternal(int)>
  4d09d4: b9401be0     	ldr	w0, [sp, #0x18]
  4d09d8: b9400000     	ldr	w0, [x0]
  4d09dc: b9003be0     	str	w0, [sp, #0x38]
  4d09e0: b9403be0     	ldr	w0, [sp, #0x38]
  4d09e4: 71001c1f     	cmp	w0, #0x7
  4d09e8: 54000480     	b.eq	0x4d0a78 <Scr_GetDvarFloat(int, VariableValue*)+0x150>
  4d09ec: b9403be0     	ldr	w0, [sp, #0x38]
  4d09f0: 7100141f     	cmp	w0, #0x5
  4d09f4: 54000420     	b.eq	0x4d0a78 <Scr_GetDvarFloat(int, VariableValue*)+0x150>
  4d09f8: b9401be0     	ldr	w0, [sp, #0x18]
  4d09fc: 11001000     	add	w0, w0, #0x4
  4d0a00: 2a0003e0     	mov	w0, w0
  4d0a04: b9400000     	ldr	w0, [x0]
  4d0a08: b9003be0     	str	w0, [sp, #0x38]
  4d0a0c: b9403be0     	ldr	w0, [sp, #0x38]
  4d0a10: 7100001f     	cmp	w0, #0x0
  4d0a14: 54000061     	b.ne	0x4d0a20 <Scr_GetDvarFloat(int, VariableValue*)+0xf8>
  4d0a18: b9004fff     	str	wzr, [sp, #0x4c]
  4d0a1c: 1400000d     	b	0x4d0a50 <Scr_GetDvarFloat(int, VariableValue*)+0x128>
  4d0a20: f000a180     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  4d0a24: b945d800     	ldr	w0, [x0, #0x5d8]
  4d0a28: b9400002     	ldr	w2, [x0]
  4d0a2c: b9403be1     	ldr	w1, [sp, #0x38]
  4d0a30: 2a0103e0     	mov	w0, w1
  4d0a34: 531f7800     	lsl	w0, w0, #1
  4d0a38: 0b010000     	add	w0, w0, w1
  4d0a3c: 531d7000     	lsl	w0, w0, #3
  4d0a40: 11001000     	add	w0, w0, #0x4
  4d0a44: 2a0203e1     	mov	w1, w2
  4d0a48: 0b010000     	add	w0, w0, w1
  4d0a4c: b9004fe0     	str	w0, [sp, #0x4c]
  4d0a50: b9404fe0     	ldr	w0, [sp, #0x4c]
  4d0a54: 942a6983     	bl	0xf6b060 <SV_Archived_Dvar_GetVariantString(char*)>
  4d0a58: b9004fe0     	str	w0, [sp, #0x4c]
  4d0a5c: b9404fe0     	ldr	w0, [sp, #0x4c]
  4d0a60: 941c5a50     	bl	0xbe73a0 <atof(char*)>
  4d0a64: fd0023e0     	str	d0, [sp, #0x40]
  4d0a68: b9401be1     	ldr	w1, [sp, #0x18]
  4d0a6c: b9401fe0     	ldr	w0, [sp, #0x1c]
  4d0a70: 97fb0e4f     	bl	0x3943ac <RemoveRefToValue(int, VariableValue*)>
  4d0a74: 14000033     	b	0x4d0b40 <Scr_GetDvarFloat(int, VariableValue*)+0x218>
  4d0a78: b9401be0     	ldr	w0, [sp, #0x18]
  4d0a7c: b9400400     	ldr	w0, [x0, #0x4]
  4d0a80: 940875ec     	bl	0x6ee230 <Dvar_FindMalleableVar(int)>
  4d0a84: b90037e0     	str	w0, [sp, #0x34]
  4d0a88: b94037e0     	ldr	w0, [sp, #0x34]
  4d0a8c: 7100001f     	cmp	w0, #0x0
  4d0a90: 540000e1     	b.ne	0x4d0aac <Scr_GetDvarFloat(int, VariableValue*)+0x184>
  4d0a94: b9401be0     	ldr	w0, [sp, #0x18]
  4d0a98: 528000c1     	mov	w1, #0x6                // =6
  4d0a9c: b9000001     	str	w1, [x0]
  4d0aa0: b9401be0     	ldr	w0, [sp, #0x18]
  4d0aa4: b900041f     	str	wzr, [x0, #0x4]
  4d0aa8: 14000033     	b	0x4d0b74 <Scr_GetDvarFloat(int, VariableValue*)+0x24c>
  4d0aac: b94037e0     	ldr	w0, [sp, #0x34]
  4d0ab0: b9401000     	ldr	w0, [x0, #0x10]
  4d0ab4: 7100081f     	cmp	w0, #0x2
  4d0ab8: 540001a1     	b.ne	0x4d0aec <Scr_GetDvarFloat(int, VariableValue*)+0x1c4>
  4d0abc: b94037e0     	ldr	w0, [sp, #0x34]
  4d0ac0: 11006000     	add	w0, w0, #0x18
  4d0ac4: 2a0003e0     	mov	w0, w0
  4d0ac8: 940014fe     	bl	0x4d5ec0 <VariableUnion ghidra_bitcast<VariableUnion, int>(int const&)>
  4d0acc: b9002be0     	str	w0, [sp, #0x28]
  4d0ad0: b9401be0     	ldr	w0, [sp, #0x18]
  4d0ad4: 528000c1     	mov	w1, #0x6                // =6
  4d0ad8: b9000001     	str	w1, [x0]
  4d0adc: b9401be0     	ldr	w0, [sp, #0x18]
  4d0ae0: b9402be1     	ldr	w1, [sp, #0x28]
  4d0ae4: b9000401     	str	w1, [x0, #0x4]
  4d0ae8: 14000023     	b	0x4d0b74 <Scr_GetDvarFloat(int, VariableValue*)+0x24c>
  4d0aec: b94037e0     	ldr	w0, [sp, #0x34]
  4d0af0: b9401000     	ldr	w0, [x0, #0x10]
  4d0af4: 7100181f     	cmp	w0, #0x6
  4d0af8: 540001c1     	b.ne	0x4d0b30 <Scr_GetDvarFloat(int, VariableValue*)+0x208>
  4d0afc: b94037e0     	ldr	w0, [sp, #0x34]
  4d0b00: b9401800     	ldr	w0, [x0, #0x18]
  4d0b04: b9003be0     	str	w0, [sp, #0x38]
  4d0b08: b9401be0     	ldr	w0, [sp, #0x18]
  4d0b0c: 528000c1     	mov	w1, #0x6                // =6
  4d0b10: b9000001     	str	w1, [x0]
  4d0b14: b9401be0     	ldr	w0, [sp, #0x18]
  4d0b18: 11001000     	add	w0, w0, #0x4
  4d0b1c: 2a0003e0     	mov	w0, w0
  4d0b20: bd403bff     	ldr	s31, [sp, #0x38]
  4d0b24: 5e21dbff     	scvtf	s31, s31
  4d0b28: bd00001f     	str	s31, [x0]
  4d0b2c: 14000012     	b	0x4d0b74 <Scr_GetDvarFloat(int, VariableValue*)+0x24c>
  4d0b30: b94037e0     	ldr	w0, [sp, #0x34]
  4d0b34: b9401800     	ldr	w0, [x0, #0x18]
  4d0b38: 941c5a1a     	bl	0xbe73a0 <atof(char*)>
  4d0b3c: fd0023e0     	str	d0, [sp, #0x40]
  4d0b40: fd4023ff     	ldr	d31, [sp, #0x40]
  4d0b44: 1e6243ff     	fcvt	s31, d31
  4d0b48: bd0033ff     	str	s31, [sp, #0x30]
  4d0b4c: 9100c3e0     	add	x0, sp, #0x30
  4d0b50: 940014d1     	bl	0x4d5e94 <VariableValue* ghidra_bitcast<VariableValue*, float>(float const&)>
  4d0b54: b9001be0     	str	w0, [sp, #0x18]
  4d0b58: b9403fe0     	ldr	w0, [sp, #0x3c]
  4d0b5c: 528000c1     	mov	w1, #0x6                // =6
  4d0b60: b9000001     	str	w1, [x0]
  4d0b64: b9403fe0     	ldr	w0, [sp, #0x3c]
  4d0b68: b9401be1     	ldr	w1, [sp, #0x18]
  4d0b6c: b9000401     	str	w1, [x0, #0x4]
  4d0b70: d503201f     	nop
  4d0b74: a8c57bfd     	ldp	x29, x30, [sp], #0x50
  4d0b78: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

005b6ad0 <BuiltIn_GetMethod(char**, int*, int*, int*)>:
  5b6ad0: d100c3ff     	sub	sp, sp, #0x30
  5b6ad4: b9000fe0     	str	w0, [sp, #0xc]
  5b6ad8: b9000be1     	str	w1, [sp, #0x8]
  5b6adc: b90007e2     	str	w2, [sp, #0x4]
  5b6ae0: b90003e3     	str	w3, [sp]
  5b6ae4: b9001fff     	str	wzr, [sp, #0x1c]
  5b6ae8: b90023ff     	str	wzr, [sp, #0x20]
  5b6aec: d0009a61     	adrp	x1, 0x1904000 <_GLOBAL_OFFSET_TABLE_+0x7a98>
  5b6af0: b9444c21     	ldr	w1, [x1, #0x44c]
  5b6af4: b94023e0     	ldr	w0, [sp, #0x20]
  5b6af8: 0b000020     	add	w0, w1, w0
  5b6afc: 2a0003e0     	mov	w0, w0
  5b6b00: b9400000     	ldr	w0, [x0]
  5b6b04: b90027e0     	str	w0, [sp, #0x24]
  5b6b08: b9400fe0     	ldr	w0, [sp, #0xc]
  5b6b0c: b9400000     	ldr	w0, [x0]
  5b6b10: b9002fe0     	str	w0, [sp, #0x2c]
  5b6b14: b9402fe0     	ldr	w0, [sp, #0x2c]
  5b6b18: 39400000     	ldrb	w0, [x0]
  5b6b1c: 39006be0     	strb	w0, [sp, #0x1a]
  5b6b20: b94027e0     	ldr	w0, [sp, #0x24]
  5b6b24: 39400000     	ldrb	w0, [x0]
  5b6b28: 39406be1     	ldrb	w1, [sp, #0x1a]
  5b6b2c: 6b00003f     	cmp	w1, w0
  5b6b30: 1a9f27e0     	cset	w0, lo
  5b6b34: 39006fe0     	strb	w0, [sp, #0x1b]
  5b6b38: b94027e0     	ldr	w0, [sp, #0x24]
  5b6b3c: 39400000     	ldrb	w0, [x0]
  5b6b40: 39406be1     	ldrb	w1, [sp, #0x1a]
  5b6b44: 6b00003f     	cmp	w1, w0
  5b6b48: 54000160     	b.eq	0x5b6b74 <BuiltIn_GetMethod(char**, int*, int*, int*)+0xa4>
  5b6b4c: d503201f     	nop
  5b6b50: 14000002     	b	0x5b6b58 <BuiltIn_GetMethod(char**, int*, int*, int*)+0x88>
  5b6b54: d503201f     	nop
  5b6b58: 39406fe1     	ldrb	w1, [sp, #0x1b]
  5b6b5c: 39406fe0     	ldrb	w0, [sp, #0x1b]
  5b6b60: 0b000020     	add	w0, w1, w0
  5b6b64: 52800021     	mov	w1, #0x1                // =1
  5b6b68: 4b000020     	sub	w0, w1, w0
  5b6b6c: b9002be0     	str	w0, [sp, #0x28]
  5b6b70: 14000022     	b	0x5b6bf8 <BuiltIn_GetMethod(char**, int*, int*, int*)+0x128>
  5b6b74: 39406be0     	ldrb	w0, [sp, #0x1a]
  5b6b78: 7100001f     	cmp	w0, #0x0
  5b6b7c: 540003a0     	b.eq	0x5b6bf0 <BuiltIn_GetMethod(char**, int*, int*, int*)+0x120>
  5b6b80: b9402fe0     	ldr	w0, [sp, #0x2c]
  5b6b84: 39400400     	ldrb	w0, [x0, #0x1]
  5b6b88: 39006be0     	strb	w0, [sp, #0x1a]
  5b6b8c: b94027e0     	ldr	w0, [sp, #0x24]
  5b6b90: 11000400     	add	w0, w0, #0x1
  5b6b94: 2a0003e0     	mov	w0, w0
  5b6b98: 39400000     	ldrb	w0, [x0]
  5b6b9c: 39406be1     	ldrb	w1, [sp, #0x1a]
  5b6ba0: 6b00003f     	cmp	w1, w0
  5b6ba4: 1a9f27e0     	cset	w0, lo
  5b6ba8: 39006fe0     	strb	w0, [sp, #0x1b]
  5b6bac: b94027e0     	ldr	w0, [sp, #0x24]
  5b6bb0: 11000400     	add	w0, w0, #0x1
  5b6bb4: 2a0003e0     	mov	w0, w0
  5b6bb8: 39400000     	ldrb	w0, [x0]
  5b6bbc: 39406be1     	ldrb	w1, [sp, #0x1a]
  5b6bc0: 6b00003f     	cmp	w1, w0
  5b6bc4: 54fffc81     	b.ne	0x5b6b54 <BuiltIn_GetMethod(char**, int*, int*, int*)+0x84>
  5b6bc8: b9402fe0     	ldr	w0, [sp, #0x2c]
  5b6bcc: 11000800     	add	w0, w0, #0x2
  5b6bd0: b9002fe0     	str	w0, [sp, #0x2c]
  5b6bd4: b94027e0     	ldr	w0, [sp, #0x24]
  5b6bd8: 11000800     	add	w0, w0, #0x2
  5b6bdc: b90027e0     	str	w0, [sp, #0x24]
  5b6be0: 39406be0     	ldrb	w0, [sp, #0x1a]
  5b6be4: 7100001f     	cmp	w0, #0x0
  5b6be8: 54fff961     	b.ne	0x5b6b14 <BuiltIn_GetMethod(char**, int*, int*, int*)+0x44>
  5b6bec: 14000002     	b	0x5b6bf4 <BuiltIn_GetMethod(char**, int*, int*, int*)+0x124>
  5b6bf0: d503201f     	nop
  5b6bf4: b9002bff     	str	wzr, [sp, #0x28]
  5b6bf8: b9402be0     	ldr	w0, [sp, #0x28]
  5b6bfc: 7100001f     	cmp	w0, #0x0
  5b6c00: 54000801     	b.ne	0x5b6d00 <BuiltIn_GetMethod(char**, int*, int*, int*)+0x230>
  5b6c04: d0009a62     	adrp	x2, 0x1904000 <_GLOBAL_OFFSET_TABLE_+0x7a98>
  5b6c08: b9444c42     	ldr	w2, [x2, #0x44c]
  5b6c0c: b9401fe1     	ldr	w1, [sp, #0x1c]
  5b6c10: 2a0103e0     	mov	w0, w1
  5b6c14: 531f7800     	lsl	w0, w0, #1
  5b6c18: 0b010000     	add	w0, w0, w1
  5b6c1c: 531d7000     	lsl	w0, w0, #3
  5b6c20: 11004000     	add	w0, w0, #0x10
  5b6c24: 93407c00     	sxtw	x0, w0
  5b6c28: 8b000040     	add	x0, x2, x0
  5b6c2c: b9400400     	ldr	w0, [x0, #0x4]
  5b6c30: b9002be0     	str	w0, [sp, #0x28]
  5b6c34: d0009a62     	adrp	x2, 0x1904000 <_GLOBAL_OFFSET_TABLE_+0x7a98>
  5b6c38: b9444c42     	ldr	w2, [x2, #0x44c]
  5b6c3c: b9401fe1     	ldr	w1, [sp, #0x1c]
  5b6c40: 2a0103e0     	mov	w0, w1
  5b6c44: 531f7800     	lsl	w0, w0, #1
  5b6c48: 0b010000     	add	w0, w0, w1
  5b6c4c: 531d7000     	lsl	w0, w0, #3
  5b6c50: 93407c00     	sxtw	x0, w0
  5b6c54: b8606841     	ldr	w1, [x2, x0]
  5b6c58: b9400fe0     	ldr	w0, [sp, #0xc]
  5b6c5c: b9000001     	str	w1, [x0]
  5b6c60: b9400be0     	ldr	w0, [sp, #0x8]
  5b6c64: b9402be1     	ldr	w1, [sp, #0x28]
  5b6c68: b9000001     	str	w1, [x0]
  5b6c6c: d0009a62     	adrp	x2, 0x1904000 <_GLOBAL_OFFSET_TABLE_+0x7a98>
  5b6c70: b9444c42     	ldr	w2, [x2, #0x44c]
  5b6c74: b9401fe1     	ldr	w1, [sp, #0x1c]
  5b6c78: 2a0103e0     	mov	w0, w1
  5b6c7c: 531f7800     	lsl	w0, w0, #1
  5b6c80: 0b010000     	add	w0, w0, w1
  5b6c84: 531d7000     	lsl	w0, w0, #3
  5b6c88: 93407c00     	sxtw	x0, w0
  5b6c8c: 8b000040     	add	x0, x2, x0
  5b6c90: b9400801     	ldr	w1, [x0, #0x8]
  5b6c94: b94007e0     	ldr	w0, [sp, #0x4]
  5b6c98: b9000001     	str	w1, [x0]
  5b6c9c: d0009a62     	adrp	x2, 0x1904000 <_GLOBAL_OFFSET_TABLE_+0x7a98>
  5b6ca0: b9444c42     	ldr	w2, [x2, #0x44c]
  5b6ca4: b9401fe1     	ldr	w1, [sp, #0x1c]
  5b6ca8: 2a0103e0     	mov	w0, w1
  5b6cac: 531f7800     	lsl	w0, w0, #1
  5b6cb0: 0b010000     	add	w0, w0, w1
  5b6cb4: 531d7000     	lsl	w0, w0, #3
  5b6cb8: 11004000     	add	w0, w0, #0x10
  5b6cbc: 93407c00     	sxtw	x0, w0
  5b6cc0: b8606840     	ldr	w0, [x2, x0]
  5b6cc4: b90017e0     	str	w0, [sp, #0x14]
  5b6cc8: d0009a62     	adrp	x2, 0x1904000 <_GLOBAL_OFFSET_TABLE_+0x7a98>
  5b6ccc: b9444c42     	ldr	w2, [x2, #0x44c]
  5b6cd0: b9401fe1     	ldr	w1, [sp, #0x1c]
  5b6cd4: 2a0103e0     	mov	w0, w1
  5b6cd8: 531f7800     	lsl	w0, w0, #1
  5b6cdc: 0b010000     	add	w0, w0, w1
  5b6ce0: 531d7000     	lsl	w0, w0, #3
  5b6ce4: 93407c00     	sxtw	x0, w0
  5b6ce8: 8b000040     	add	x0, x2, x0
  5b6cec: b9400c01     	ldr	w1, [x0, #0xc]
  5b6cf0: b94003e0     	ldr	w0, [sp]
  5b6cf4: b9000001     	str	w1, [x0]
  5b6cf8: b94017e0     	ldr	w0, [sp, #0x14]
  5b6cfc: 1400000c     	b	0x5b6d2c <BuiltIn_GetMethod(char**, int*, int*, int*)+0x25c>
  5b6d00: b94023e0     	ldr	w0, [sp, #0x20]
  5b6d04: 11006000     	add	w0, w0, #0x18
  5b6d08: b90023e0     	str	w0, [sp, #0x20]
  5b6d0c: b9401fe0     	ldr	w0, [sp, #0x1c]
  5b6d10: 11000400     	add	w0, w0, #0x1
  5b6d14: b9001fe0     	str	w0, [sp, #0x1c]
  5b6d18: b94023e1     	ldr	w1, [sp, #0x20]
  5b6d1c: 528359e0     	mov	w0, #0x1acf             // =6863
  5b6d20: 6b00003f     	cmp	w1, w0
  5b6d24: 54ffee49     	b.ls	0x5b6aec <BuiltIn_GetMethod(char**, int*, int*, int*)+0x1c>
  5b6d28: d2800000     	mov	x0, #0x0                // =0
  5b6d2c: 9100c3ff     	add	sp, sp, #0x30
  5b6d30: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

0068d334 <CScr_SetSavedDvar()>:
  68d334: d110c3ff     	sub	sp, sp, #0x430
  68d338: a9007bfd     	stp	x29, x30, [sp]
  68d33c: 910003fd     	mov	x29, sp
  68d340: 52800001     	mov	w1, #0x0                // =0
  68d344: 52800020     	mov	w0, #0x1                // =1
  68d348: 940a51dc     	bl	0x921ab8 <Scr_GetConstString(int, unsigned int)>
  68d34c: b90423e0     	str	w0, [sp, #0x420]
  68d350: b94423e0     	ldr	w0, [sp, #0x420]
  68d354: 7100001f     	cmp	w0, #0x0
  68d358: 54000061     	b.ne	0x68d364 <CScr_SetSavedDvar()+0x30>
  68d35c: b9042fff     	str	wzr, [sp, #0x42c]
  68d360: 1400000d     	b	0x68d394 <CScr_SetSavedDvar()+0x60>
  68d364: d00093a0     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  68d368: b945d800     	ldr	w0, [x0, #0x5d8]
  68d36c: b9400002     	ldr	w2, [x0]
  68d370: b94423e1     	ldr	w1, [sp, #0x420]
  68d374: 2a0103e0     	mov	w0, w1
  68d378: 531f7800     	lsl	w0, w0, #1
  68d37c: 0b010000     	add	w0, w0, w1
  68d380: 531d7000     	lsl	w0, w0, #3
  68d384: 11001000     	add	w0, w0, #0x4
  68d388: 2a0203e1     	mov	w1, w2
  68d38c: 0b010000     	add	w0, w0, w1
  68d390: b9042fe0     	str	w0, [sp, #0x42c]
  68d394: 900093c0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  68d398: b94c0c00     	ldr	w0, [x0, #0xc0c]
  68d39c: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  68d3a0: b942c400     	ldr	w0, [x0, #0x2c4]
  68d3a4: 7100041f     	cmp	w0, #0x1
  68d3a8: 54000208     	b.hi	0x68d3e8 <CScr_SetSavedDvar()+0xb4>
  68d3ac: 52800041     	mov	w1, #0x2                // =2
  68d3b0: f0005940     	adrp	x0, 0x11b8000 <NAN+0x7a8>
  68d3b4: 111b4000     	add	w0, w0, #0x6d0
  68d3b8: 9421628c     	bl	0xee5de8 <va(char*, ...)>
  68d3bc: b90427e0     	str	w0, [sp, #0x424]
  68d3c0: b94427e1     	ldr	w1, [sp, #0x424]
  68d3c4: 52800020     	mov	w0, #0x1                // =1
  68d3c8: 97f9377f     	bl	0x4db1c4 <Scr_SetErrorMessage(int, char*)>
  68d3cc: 900093c0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  68d3d0: b94c0c00     	ldr	w0, [x0, #0xc0c]
  68d3d4: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  68d3d8: 390af81f     	strb	wzr, [x0, #0x2be]
  68d3dc: 52800020     	mov	w0, #0x1                // =1
  68d3e0: 97f90304     	bl	0x4cdff0 <Scr_ErrorInternal(int)>
  68d3e4: 14000015     	b	0x68d438 <CScr_SetSavedDvar()+0x104>
  68d3e8: 900093c0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  68d3ec: b94c0c00     	ldr	w0, [x0, #0xc0c]
  68d3f0: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  68d3f4: b942b800     	ldr	w0, [x0, #0x2b8]
  68d3f8: 51002000     	sub	w0, w0, #0x8
  68d3fc: 2a0003e0     	mov	w0, w0
  68d400: b9400000     	ldr	w0, [x0]
  68d404: 71000c1f     	cmp	w0, #0x3
  68d408: 54000181     	b.ne	0x68d438 <CScr_SetSavedDvar()+0x104>
  68d40c: f0005940     	adrp	x0, 0x11b8000 <NAN+0x7a8>
  68d410: 111f0001     	add	w1, w0, #0x7c0
  68d414: 52800020     	mov	w0, #0x1                // =1
  68d418: 97f9376b     	bl	0x4db1c4 <Scr_SetErrorMessage(int, char*)>
  68d41c: 900093c0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  68d420: b94c0c00     	ldr	w0, [x0, #0xc0c]
  68d424: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  68d428: 390af81f     	strb	wzr, [x0, #0x2be]
  68d42c: 52800020     	mov	w0, #0x1                // =1
  68d430: 97f902f0     	bl	0x4cdff0 <Scr_ErrorInternal(int)>
  68d434: 14000097     	b	0x68d690 <CScr_SetSavedDvar()+0x35c>
  68d438: 52800021     	mov	w1, #0x1                // =1
  68d43c: 52800020     	mov	w0, #0x1                // =1
  68d440: 940a519e     	bl	0x921ab8 <Scr_GetConstString(int, unsigned int)>
  68d444: b90423e0     	str	w0, [sp, #0x420]
  68d448: b94423e0     	ldr	w0, [sp, #0x420]
  68d44c: 7100001f     	cmp	w0, #0x0
  68d450: 54000061     	b.ne	0x68d45c <CScr_SetSavedDvar()+0x128>
  68d454: b90427ff     	str	wzr, [sp, #0x424]
  68d458: 1400000d     	b	0x68d48c <CScr_SetSavedDvar()+0x158>
  68d45c: d00093a0     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  68d460: b945d800     	ldr	w0, [x0, #0x5d8]
  68d464: b9400002     	ldr	w2, [x0]
  68d468: b94423e1     	ldr	w1, [sp, #0x420]
  68d46c: 2a0103e0     	mov	w0, w1
  68d470: 531f7800     	lsl	w0, w0, #1
  68d474: 0b010000     	add	w0, w0, w1
  68d478: 531d7000     	lsl	w0, w0, #3
  68d47c: 11001000     	add	w0, w0, #0x4
  68d480: 2a0203e1     	mov	w1, w2
  68d484: 0b010000     	add	w0, w0, w1
  68d488: b90427e0     	str	w0, [sp, #0x424]
  68d48c: 910043e0     	add	x0, sp, #0x10
  68d490: 52808002     	mov	w2, #0x400              // =1024
  68d494: 52800001     	mov	w1, #0x0                // =0
  68d498: 9415d22a     	bl	0xc01d40 <memset(unsigned char*, unsigned char, unsigned long)>
  68d49c: b9042bff     	str	wzr, [sp, #0x428]
  68d4a0: b9442be0     	ldr	w0, [sp, #0x428]
  68d4a4: 910043e1     	add	x1, sp, #0x10
  68d4a8: 0b010000     	add	w0, w0, w1
  68d4ac: b9041fe0     	str	w0, [sp, #0x41c]
  68d4b0: b94427e0     	ldr	w0, [sp, #0x424]
  68d4b4: 910043e1     	add	x1, sp, #0x10
  68d4b8: 4b010000     	sub	w0, w0, w1
  68d4bc: 2a0003e1     	mov	w1, w0
  68d4c0: b9441fe0     	ldr	w0, [sp, #0x41c]
  68d4c4: 0b010000     	add	w0, w0, w1
  68d4c8: 2a0003e0     	mov	w0, w0
  68d4cc: 39400000     	ldrb	w0, [x0]
  68d4d0: 39106fe0     	strb	w0, [sp, #0x41b]
  68d4d4: 39506fe0     	ldrb	w0, [sp, #0x41b]
  68d4d8: 7100001f     	cmp	w0, #0x0
  68d4dc: 54000240     	b.eq	0x68d524 <CScr_SetSavedDvar()+0x1f0>
  68d4e0: b9441fe0     	ldr	w0, [sp, #0x41c]
  68d4e4: 39506fe1     	ldrb	w1, [sp, #0x41b]
  68d4e8: 39000001     	strb	w1, [x0]
  68d4ec: 39506fe0     	ldrb	w0, [sp, #0x41b]
  68d4f0: 7100881f     	cmp	w0, #0x22
  68d4f4: 54000081     	b.ne	0x68d504 <CScr_SetSavedDvar()+0x1d0>
  68d4f8: b9441fe0     	ldr	w0, [sp, #0x41c]
  68d4fc: 528004e1     	mov	w1, #0x27               // =39
  68d500: 39000001     	strb	w1, [x0]
  68d504: b9442be0     	ldr	w0, [sp, #0x428]
  68d508: 11000400     	add	w0, w0, #0x1
  68d50c: b9042be0     	str	w0, [sp, #0x428]
  68d510: b9442be1     	ldr	w1, [sp, #0x428]
  68d514: 5289ffe0     	mov	w0, #0x4fff             // =20479
  68d518: 6b00003f     	cmp	w1, w0
  68d51c: 54fffc2d     	b.le	0x68d4a0 <CScr_SetSavedDvar()+0x16c>
  68d520: 14000002     	b	0x68d528 <CScr_SetSavedDvar()+0x1f4>
  68d524: d503201f     	nop
  68d528: b9442fe0     	ldr	w0, [sp, #0x42c]
  68d52c: 7100001f     	cmp	w0, #0x0
  68d530: 54000261     	b.ne	0x68d57c <CScr_SetSavedDvar()+0x248>
  68d534: d503201f     	nop
  68d538: 14000002     	b	0x68d540 <CScr_SetSavedDvar()+0x20c>
  68d53c: d503201f     	nop
  68d540: b9442fe1     	ldr	w1, [sp, #0x42c]
  68d544: f0005940     	adrp	x0, 0x11b8000 <NAN+0x7a8>
  68d548: 11200000     	add	w0, w0, #0x800
  68d54c: 94216227     	bl	0xee5de8 <va(char*, ...)>
  68d550: b9042fe0     	str	w0, [sp, #0x42c]
  68d554: b9442fe1     	ldr	w1, [sp, #0x42c]
  68d558: 52800020     	mov	w0, #0x1                // =1
  68d55c: 97f9371a     	bl	0x4db1c4 <Scr_SetErrorMessage(int, char*)>
  68d560: 900093c0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  68d564: b94c0c00     	ldr	w0, [x0, #0xc0c]
  68d568: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  68d56c: 390af81f     	strb	wzr, [x0, #0x2be]
  68d570: 52800020     	mov	w0, #0x1                // =1
  68d574: 97f9029f     	bl	0x4cdff0 <Scr_ErrorInternal(int)>
  68d578: 14000046     	b	0x68d690 <CScr_SetSavedDvar()+0x35c>
  68d57c: b9442fe0     	ldr	w0, [sp, #0x42c]
  68d580: b90427e0     	str	w0, [sp, #0x424]
  68d584: b9442fe0     	ldr	w0, [sp, #0x42c]
  68d588: 39c00000     	ldrsb	w0, [x0]
  68d58c: 7100001f     	cmp	w0, #0x0
  68d590: 54000620     	b.eq	0x68d654 <CScr_SetSavedDvar()+0x320>
  68d594: b94427e0     	ldr	w0, [sp, #0x424]
  68d598: 39400000     	ldrb	w0, [x0]
  68d59c: 39106be0     	strb	w0, [sp, #0x41a]
  68d5a0: 39d06be0     	ldrsb	w0, [sp, #0x41a]
  68d5a4: 94151a23     	bl	0xbd3e30 <isalnum(int)>
  68d5a8: b9042be0     	str	w0, [sp, #0x428]
  68d5ac: b9442be0     	ldr	w0, [sp, #0x428]
  68d5b0: 7100001f     	cmp	w0, #0x0
  68d5b4: 54000081     	b.ne	0x68d5c4 <CScr_SetSavedDvar()+0x290>
  68d5b8: 39d06be0     	ldrsb	w0, [sp, #0x41a]
  68d5bc: 71017c1f     	cmp	w0, #0x5f
  68d5c0: 54fffbe1     	b.ne	0x68d53c <CScr_SetSavedDvar()+0x208>
  68d5c4: b94427e0     	ldr	w0, [sp, #0x424]
  68d5c8: 11000400     	add	w0, w0, #0x1
  68d5cc: b90427e0     	str	w0, [sp, #0x424]
  68d5d0: b94427e0     	ldr	w0, [sp, #0x424]
  68d5d4: 39c00000     	ldrsb	w0, [x0]
  68d5d8: 7100001f     	cmp	w0, #0x0
  68d5dc: 54fffdc1     	b.ne	0x68d594 <CScr_SetSavedDvar()+0x260>
  68d5e0: b9442fe0     	ldr	w0, [sp, #0x42c]
  68d5e4: 39c00000     	ldrsb	w0, [x0]
  68d5e8: 7100001f     	cmp	w0, #0x0
  68d5ec: 54000340     	b.eq	0x68d654 <CScr_SetSavedDvar()+0x320>
  68d5f0: 52800001     	mov	w1, #0x0                // =0
  68d5f4: b9442fe0     	ldr	w0, [sp, #0x42c]
  68d5f8: 9408adbf     	bl	0x8b8cf4 <Com_HashString(char*, int)>
  68d5fc: b9042be0     	str	w0, [sp, #0x428]
  68d600: b9442be0     	ldr	w0, [sp, #0x428]
  68d604: 9401830b     	bl	0x6ee230 <Dvar_FindMalleableVar(int)>
  68d608: b90417e0     	str	w0, [sp, #0x414]
  68d60c: b94417e0     	ldr	w0, [sp, #0x414]
  68d610: 7100001f     	cmp	w0, #0x0
  68d614: 54000200     	b.eq	0x68d654 <CScr_SetSavedDvar()+0x320>
  68d618: b94417e0     	ldr	w0, [sp, #0x414]
  68d61c: b9400c00     	ldr	w0, [x0, #0xc]
  68d620: 12140000     	and	w0, w0, #0x1000
  68d624: 7100001f     	cmp	w0, #0x0
  68d628: 540000e0     	b.eq	0x68d644 <CScr_SetSavedDvar()+0x310>
  68d62c: 910043e0     	add	x0, sp, #0x10
  68d630: 52800042     	mov	w2, #0x2                // =2
  68d634: 2a0003e1     	mov	w1, w0
  68d638: b9442fe0     	ldr	w0, [sp, #0x42c]
  68d63c: 940c692e     	bl	0x9a7af4 <Dvar_SetFromStringByNameFromSource(char*, char*, int)>
  68d640: 14000014     	b	0x68d690 <CScr_SetSavedDvar()+0x35c>
  68d644: f0005940     	adrp	x0, 0x11b8000 <NAN+0x7a8>
  68d648: 1120a000     	add	w0, w0, #0x828
  68d64c: b9042fe0     	str	w0, [sp, #0x42c]
  68d650: 14000006     	b	0x68d668 <CScr_SetSavedDvar()+0x334>
  68d654: b9442fe1     	ldr	w1, [sp, #0x42c]
  68d658: f0005940     	adrp	x0, 0x11b8000 <NAN+0x7a8>
  68d65c: 1121c000     	add	w0, w0, #0x870
  68d660: 942161e2     	bl	0xee5de8 <va(char*, ...)>
  68d664: b9042fe0     	str	w0, [sp, #0x42c]
  68d668: b9442fe1     	ldr	w1, [sp, #0x42c]
  68d66c: 52800020     	mov	w0, #0x1                // =1
  68d670: 97f936d5     	bl	0x4db1c4 <Scr_SetErrorMessage(int, char*)>
  68d674: 900093c0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  68d678: b94c0c00     	ldr	w0, [x0, #0xc0c]
  68d67c: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  68d680: 390af81f     	strb	wzr, [x0, #0x2be]
  68d684: 52800020     	mov	w0, #0x1                // =1
  68d688: 97f9025a     	bl	0x4cdff0 <Scr_ErrorInternal(int)>
  68d68c: d503201f     	nop
  68d690: a9407bfd     	ldp	x29, x30, [sp]
  68d694: 9110c3ff     	add	sp, sp, #0x430
  68d698: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

008faa90 <Com_WriteConfig_f()>:
  8faa90: a9b57bfd     	stp	x29, x30, [sp, #-0xb0]!
  8faa94: 910003fd     	mov	x29, sp
  8faa98: 97e6391d     	bl	0x288f0c <ghidra_engine_tls_array()>
  8faa9c: 2a0003e0     	mov	w0, w0
  8faaa0: b9400000     	ldr	w0, [x0]
  8faaa4: 11005000     	add	w0, w0, #0x14
  8faaa8: 2a0003e0     	mov	w0, w0
  8faaac: b9400000     	ldr	w0, [x0]
  8faab0: 11004000     	add	w0, w0, #0x10
  8faab4: 2a0003e0     	mov	w0, w0
  8faab8: b9400000     	ldr	w0, [x0]
  8faabc: b900a3e0     	str	w0, [sp, #0xa0]
  8faac0: b940a3e0     	ldr	w0, [sp, #0xa0]
  8faac4: b9400000     	ldr	w0, [x0]
  8faac8: b900a7e0     	str	w0, [sp, #0xa4]
  8faacc: b940a7e0     	ldr	w0, [sp, #0xa4]
  8faad0: 11008400     	add	w0, w0, #0x21
  8faad4: 531e7400     	lsl	w0, w0, #2
  8faad8: b940a3e1     	ldr	w1, [sp, #0xa0]
  8faadc: 0b000020     	add	w0, w1, w0
  8faae0: 2a0003e0     	mov	w0, w0
  8faae4: b9400000     	ldr	w0, [x0]
  8faae8: 7100081f     	cmp	w0, #0x2
  8faaec: 540000c0     	b.eq	0x8fab04 <Com_WriteConfig_f()+0x74>
  8faaf0: f00046e0     	adrp	x0, 0x11d9000 <NAN+0x1e8>
  8faaf4: 111e8001     	add	w1, w0, #0x7a0
  8faaf8: 52800000     	mov	w0, #0x0                // =0
  8faafc: 97fff6ba     	bl	0x8f85e4 <Com_Printf(int, char*, ...)>
  8fab00: 1400004c     	b	0x8fac30 <Com_WriteConfig_f()+0x1a0>
  8fab04: b940a7e0     	ldr	w0, [sp, #0xa4]
  8fab08: 11008400     	add	w0, w0, #0x21
  8fab0c: 531e7400     	lsl	w0, w0, #2
  8fab10: b940a3e1     	ldr	w1, [sp, #0xa0]
  8fab14: 0b000020     	add	w0, w1, w0
  8fab18: 2a0003e0     	mov	w0, w0
  8fab1c: b9400000     	ldr	w0, [x0]
  8fab20: 7100041f     	cmp	w0, #0x1
  8fab24: 540000ac     	b.gt	0x8fab38 <Com_WriteConfig_f()+0xa8>
  8fab28: f00046e0     	adrp	x0, 0x11d9000 <NAN+0x1e8>
  8fab2c: 11108000     	add	w0, w0, #0x420
  8fab30: b900afe0     	str	w0, [sp, #0xac]
  8fab34: 14000011     	b	0x8fab78 <Com_WriteConfig_f()+0xe8>
  8fab38: b940a7e0     	ldr	w0, [sp, #0xa4]
  8fab3c: 1100a400     	add	w0, w0, #0x29
  8fab40: 531e7400     	lsl	w0, w0, #2
  8fab44: b940a3e1     	ldr	w1, [sp, #0xa0]
  8fab48: 0b000020     	add	w0, w1, w0
  8fab4c: 2a0003e0     	mov	w0, w0
  8fab50: b9400000     	ldr	w0, [x0]
  8fab54: 11001000     	add	w0, w0, #0x4
  8fab58: 2a0003e0     	mov	w0, w0
  8fab5c: b9400000     	ldr	w0, [x0]
  8fab60: b900afe0     	str	w0, [sp, #0xac]
  8fab64: b940afe0     	ldr	w0, [sp, #0xac]
  8fab68: 7100001f     	cmp	w0, #0x0
  8fab6c: 54000061     	b.ne	0x8fab78 <Com_WriteConfig_f()+0xe8>
  8fab70: 390063ff     	strb	wzr, [sp, #0x18]
  8fab74: 14000024     	b	0x8fac04 <Com_WriteConfig_f()+0x174>
  8fab78: 52801000     	mov	w0, #0x80               // =128
  8fab7c: b900a7e0     	str	w0, [sp, #0xa4]
  8fab80: b940afe0     	ldr	w0, [sp, #0xac]
  8fab84: 51000400     	sub	w0, w0, #0x1
  8fab88: b900abe0     	str	w0, [sp, #0xa8]
  8fab8c: b940abe0     	ldr	w0, [sp, #0xa8]
  8fab90: 39400400     	ldrb	w0, [x0, #0x1]
  8fab94: 39027fe0     	strb	w0, [sp, #0x9f]
  8fab98: b940abe0     	ldr	w0, [sp, #0xa8]
  8fab9c: 11000400     	add	w0, w0, #0x1
  8faba0: b900abe0     	str	w0, [sp, #0xa8]
  8faba4: b940afe0     	ldr	w0, [sp, #0xac]
  8faba8: 51000400     	sub	w0, w0, #0x1
  8fabac: 2a0003e0     	mov	w0, w0
  8fabb0: 2a2003e0     	mvn	w0, w0
  8fabb4: 2a0003e1     	mov	w1, w0
  8fabb8: b940abe0     	ldr	w0, [sp, #0xa8]
  8fabbc: 0b010000     	add	w0, w0, w1
  8fabc0: 2a0003e0     	mov	w0, w0
  8fabc4: 93407c00     	sxtw	x0, w0
  8fabc8: 910063e1     	add	x1, sp, #0x18
  8fabcc: 39427fe2     	ldrb	w2, [sp, #0x9f]
  8fabd0: 38206822     	strb	w2, [x1, x0]
  8fabd4: 39c27fe0     	ldrsb	w0, [sp, #0x9f]
  8fabd8: 7100001f     	cmp	w0, #0x0
  8fabdc: 54000100     	b.eq	0x8fabfc <Com_WriteConfig_f()+0x16c>
  8fabe0: b940a7e0     	ldr	w0, [sp, #0xa4]
  8fabe4: 51000400     	sub	w0, w0, #0x1
  8fabe8: b900a7e0     	str	w0, [sp, #0xa4]
  8fabec: b940a7e0     	ldr	w0, [sp, #0xa4]
  8fabf0: 7100001f     	cmp	w0, #0x0
  8fabf4: 54fffcc1     	b.ne	0x8fab8c <Com_WriteConfig_f()+0xfc>
  8fabf8: 14000002     	b	0x8fac00 <Com_WriteConfig_f()+0x170>
  8fabfc: d503201f     	nop
  8fac00: 39027bff     	strb	wzr, [sp, #0x9e]
  8fac04: 910063e0     	add	x0, sp, #0x18
  8fac08: 94179912     	bl	0xee1050 <Com_DefaultExtension(char*)>
  8fac0c: 910063e0     	add	x0, sp, #0x18
  8fac10: 2a0003e2     	mov	w2, w0
  8fac14: f00046e0     	adrp	x0, 0x11d9000 <NAN+0x1e8>
  8fac18: 111f0001     	add	w1, w0, #0x7c0
  8fac1c: 52800000     	mov	w0, #0x0                // =0
  8fac20: 97fff671     	bl	0x8f85e4 <Com_Printf(int, char*, ...)>
  8fac24: 910063e0     	add	x0, sp, #0x18
  8fac28: 97f5a7e6     	bl	0x664bc0 <Com_WriteConfigToFile(char*)>
  8fac2c: d503201f     	nop
  8fac30: a8cb7bfd     	ldp	x29, x30, [sp], #0xb0
  8fac34: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

00ac73a4 <G_GetPlayerWeapon(playerState_s*, unsigned int)>:
  ac73a4: a9bc7bfd     	stp	x29, x30, [sp, #-0x40]!
  ac73a8: 910003fd     	mov	x29, sp
  ac73ac: b9001fe0     	str	w0, [sp, #0x1c]
  ac73b0: b9001be1     	str	w1, [sp, #0x18]
  ac73b4: b9401fe0     	ldr	w0, [sp, #0x1c]
  ac73b8: 97e05c8d     	bl	0x2de5ec <BG_UsingVehicleWeapon(playerState_s*)>
  ac73bc: b9003fe0     	str	w0, [sp, #0x3c]
  ac73c0: b9403fe0     	ldr	w0, [sp, #0x3c]
  ac73c4: 7100001f     	cmp	w0, #0x0
  ac73c8: 54000321     	b.ne	0xac742c <G_GetPlayerWeapon(playerState_s*, unsigned int)+0x88>
  ac73cc: b9401fe0     	ldr	w0, [sp, #0x1c]
  ac73d0: b940fc00     	ldr	w0, [x0, #0xfc]
  ac73d4: 12180400     	and	w0, w0, #0x300
  ac73d8: 7100001f     	cmp	w0, #0x0
  ac73dc: 54000660     	b.eq	0xac74a8 <G_GetPlayerWeapon(playerState_s*, unsigned int)+0x104>
  ac73e0: b90023ff     	str	wzr, [sp, #0x20]
  ac73e4: b9401fe0     	ldr	w0, [sp, #0x1c]
  ac73e8: b9447000     	ldr	w0, [x0, #0x470]
  ac73ec: 7100001f     	cmp	w0, #0x0
  ac73f0: 54000240     	b.eq	0xac7438 <G_GetPlayerWeapon(playerState_s*, unsigned int)+0x94>
  ac73f4: b9401fe0     	ldr	w0, [sp, #0x1c]
  ac73f8: 79c8e800     	ldrsh	w0, [x0, #0x474]
  ac73fc: 2a0003e1     	mov	w1, w0
  ac7400: 52806380     	mov	w0, #0x31c              // =796
  ac7404: 1b007c20     	mul	w0, w1, w0
  ac7408: 11038001     	add	w1, w0, #0xe0
  ac740c: 900071e0     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  ac7410: b947d400     	ldr	w0, [x0, #0x7d4]
  ac7414: 0b000020     	add	w0, w1, w0
  ac7418: 11001000     	add	w0, w0, #0x4
  ac741c: 2a0003e0     	mov	w0, w0
  ac7420: b9400000     	ldr	w0, [x0]
  ac7424: b90023e0     	str	w0, [sp, #0x20]
  ac7428: 14000004     	b	0xac7438 <G_GetPlayerWeapon(playerState_s*, unsigned int)+0x94>
  ac742c: b9401fe0     	ldr	w0, [sp, #0x1c]
  ac7430: 97ffff3f     	bl	0xac712c <G_GetPlayerVehicleWeapon(playerState_s*)>
  ac7434: b90023e0     	str	w0, [sp, #0x20]
  ac7438: 910083e0     	add	x0, sp, #0x20
  ac743c: 97dbfe0b     	bl	0x1c6c68 <Weapon_s_0 ghidra_bitcast<Weapon_s_0, unsigned int>(unsigned int const&)>
  ac7440: b9002be0     	str	w0, [sp, #0x28]
  ac7444: b9003bff     	str	wzr, [sp, #0x38]
  ac7448: 9100e3e0     	add	x0, sp, #0x38
  ac744c: 97dbfe12     	bl	0x1c6c94 <Weapon_s_0 ghidra_bitcast<Weapon_s_0, int>(int const&)>
  ac7450: b90033e0     	str	w0, [sp, #0x30]
  ac7454: 9100c3e1     	add	x1, sp, #0x30
  ac7458: 9100a3e0     	add	x0, sp, #0x28
  ac745c: 97dbfe19     	bl	0x1c6cc0 <bool ghidra_same_bits<Weapon_s_0, Weapon_s_0>(Weapon_s_0 const&, Weapon_s_0 const&)>
  ac7460: 12001c00     	and	w0, w0, #0xff
  ac7464: 52000000     	eor	w0, w0, #0x1
  ac7468: 12001c00     	and	w0, w0, #0xff
  ac746c: 12000000     	and	w0, w0, #0x1
  ac7470: 7100001f     	cmp	w0, #0x0
  ac7474: 540000c0     	b.eq	0xac748c <G_GetPlayerWeapon(playerState_s*, unsigned int)+0xe8>
  ac7478: 394083e0     	ldrb	w0, [sp, #0x20]
  ac747c: 7100001f     	cmp	w0, #0x0
  ac7480: 54000060     	b.eq	0xac748c <G_GetPlayerWeapon(playerState_s*, unsigned int)+0xe8>
  ac7484: 52800020     	mov	w0, #0x1                // =1
  ac7488: 14000002     	b	0xac7490 <G_GetPlayerWeapon(playerState_s*, unsigned int)+0xec>
  ac748c: 52800000     	mov	w0, #0x0                // =0
  ac7490: 12000000     	and	w0, w0, #0x1
  ac7494: 7100001f     	cmp	w0, #0x0
  ac7498: 540000c0     	b.eq	0xac74b0 <G_GetPlayerWeapon(playerState_s*, unsigned int)+0x10c>
  ac749c: 910083e0     	add	x0, sp, #0x20
  ac74a0: 97e44162     	bl	0x3d7a28 <Weapon ghidra_bitcast<Weapon, Weapon_s_0>(Weapon_s_0 const&)>
  ac74a4: 1400000a     	b	0xac74cc <G_GetPlayerWeapon(playerState_s*, unsigned int)+0x128>
  ac74a8: d503201f     	nop
  ac74ac: 14000002     	b	0xac74b4 <G_GetPlayerWeapon(playerState_s*, unsigned int)+0x110>
  ac74b0: d503201f     	nop
  ac74b4: b9401fe0     	ldr	w0, [sp, #0x1c]
  ac74b8: 97e05380     	bl	0x2dc2b8 <BG_GetViewmodelWeaponIndex(playerState_s*)>
  ac74bc: b90023e0     	str	w0, [sp, #0x20]
  ac74c0: 910083e0     	add	x0, sp, #0x20
  ac74c4: 97df276a     	bl	0x29126c <Weapon ghidra_bitcast<Weapon, unsigned int>(unsigned int const&)>
  ac74c8: d503201f     	nop
  ac74cc: a8c47bfd     	ldp	x29, x30, [sp], #0x40
  ac74d0: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

0074b350 <G_SaveWeaponState(weaponState_t*, gclient_t*)>:
  74b350: d10043ff     	sub	sp, sp, #0x10
  74b354: b9000fe0     	str	w0, [sp, #0xc]
  74b358: b9000be1     	str	w1, [sp, #0x8]
  74b35c: b9400fe0     	ldr	w0, [sp, #0xc]
  74b360: bd400c1f     	ldr	s31, [x0, #0xc]
  74b364: b9400be0     	ldr	w0, [sp, #0x8]
  74b368: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  74b36c: bd17b81f     	str	s31, [x0, #0x17b8]
  74b370: b9400fe0     	ldr	w0, [sp, #0xc]
  74b374: bd40241f     	ldr	s31, [x0, #0x24]
  74b378: b9400be0     	ldr	w0, [sp, #0x8]
  74b37c: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  74b380: bd17941f     	str	s31, [x0, #0x1794]
  74b384: b9400fe0     	ldr	w0, [sp, #0xc]
  74b388: bd40281f     	ldr	s31, [x0, #0x28]
  74b38c: b9400be0     	ldr	w0, [sp, #0x8]
  74b390: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  74b394: bd17981f     	str	s31, [x0, #0x1798]
  74b398: b9400fe0     	ldr	w0, [sp, #0xc]
  74b39c: bd402c1f     	ldr	s31, [x0, #0x2c]
  74b3a0: b9400be0     	ldr	w0, [sp, #0x8]
  74b3a4: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  74b3a8: bd179c1f     	str	s31, [x0, #0x179c]
  74b3ac: b9400fe0     	ldr	w0, [sp, #0xc]
  74b3b0: bd40301f     	ldr	s31, [x0, #0x30]
  74b3b4: b9400be0     	ldr	w0, [sp, #0x8]
  74b3b8: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  74b3bc: bd17a01f     	str	s31, [x0, #0x17a0]
  74b3c0: b9400fe0     	ldr	w0, [sp, #0xc]
  74b3c4: bd40341f     	ldr	s31, [x0, #0x34]
  74b3c8: b9400be0     	ldr	w0, [sp, #0x8]
  74b3cc: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  74b3d0: bd17a41f     	str	s31, [x0, #0x17a4]
  74b3d4: b9400fe0     	ldr	w0, [sp, #0xc]
  74b3d8: bd40381f     	ldr	s31, [x0, #0x38]
  74b3dc: b9400be0     	ldr	w0, [sp, #0x8]
  74b3e0: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  74b3e4: bd17a81f     	str	s31, [x0, #0x17a8]
  74b3e8: b9400fe0     	ldr	w0, [sp, #0xc]
  74b3ec: bd403c1f     	ldr	s31, [x0, #0x3c]
  74b3f0: b9400be0     	ldr	w0, [sp, #0x8]
  74b3f4: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  74b3f8: bd17ac1f     	str	s31, [x0, #0x17ac]
  74b3fc: b9400fe0     	ldr	w0, [sp, #0xc]
  74b400: bd40401f     	ldr	s31, [x0, #0x40]
  74b404: b9400be0     	ldr	w0, [sp, #0x8]
  74b408: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  74b40c: bd17b01f     	str	s31, [x0, #0x17b0]
  74b410: b9400fe0     	ldr	w0, [sp, #0xc]
  74b414: bd40441f     	ldr	s31, [x0, #0x44]
  74b418: b9400be0     	ldr	w0, [sp, #0x8]
  74b41c: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  74b420: bd17b41f     	str	s31, [x0, #0x17b4]
  74b424: b9400fe0     	ldr	w0, [sp, #0xc]
  74b428: bd40481f     	ldr	s31, [x0, #0x48]
  74b42c: b9400be0     	ldr	w0, [sp, #0x8]
  74b430: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  74b434: bd17c01f     	str	s31, [x0, #0x17c0]
  74b438: b9400fe0     	ldr	w0, [sp, #0xc]
  74b43c: bd404c1f     	ldr	s31, [x0, #0x4c]
  74b440: b9400be0     	ldr	w0, [sp, #0x8]
  74b444: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  74b448: bd17c41f     	str	s31, [x0, #0x17c4]
  74b44c: b9400fe0     	ldr	w0, [sp, #0xc]
  74b450: bd40501f     	ldr	s31, [x0, #0x50]
  74b454: b9400be0     	ldr	w0, [sp, #0x8]
  74b458: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  74b45c: bd17c81f     	str	s31, [x0, #0x17c8]
  74b460: b9400fe0     	ldr	w0, [sp, #0xc]
  74b464: bd40541f     	ldr	s31, [x0, #0x54]
  74b468: b9400be0     	ldr	w0, [sp, #0x8]
  74b46c: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  74b470: bd17881f     	str	s31, [x0, #0x1788]
  74b474: b9400fe0     	ldr	w0, [sp, #0xc]
  74b478: bd40581f     	ldr	s31, [x0, #0x58]
  74b47c: b9400be0     	ldr	w0, [sp, #0x8]
  74b480: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  74b484: bd178c1f     	str	s31, [x0, #0x178c]
  74b488: b9400fe0     	ldr	w0, [sp, #0xc]
  74b48c: bd405c1f     	ldr	s31, [x0, #0x5c]
  74b490: b9400be0     	ldr	w0, [sp, #0x8]
  74b494: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  74b498: bd17901f     	str	s31, [x0, #0x1790]
  74b49c: b9400fe0     	ldr	w0, [sp, #0xc]
  74b4a0: bd40601f     	ldr	s31, [x0, #0x60]
  74b4a4: b9400be0     	ldr	w0, [sp, #0x8]
  74b4a8: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  74b4ac: bd177c1f     	str	s31, [x0, #0x177c]
  74b4b0: b9400fe0     	ldr	w0, [sp, #0xc]
  74b4b4: bd40641f     	ldr	s31, [x0, #0x64]
  74b4b8: b9400be0     	ldr	w0, [sp, #0x8]
  74b4bc: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  74b4c0: bd17801f     	str	s31, [x0, #0x1780]
  74b4c4: b9400fe0     	ldr	w0, [sp, #0xc]
  74b4c8: bd40681f     	ldr	s31, [x0, #0x68]
  74b4cc: b9400be0     	ldr	w0, [sp, #0x8]
  74b4d0: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  74b4d4: bd17841f     	str	s31, [x0, #0x1784]
  74b4d8: b9400fe0     	ldr	w0, [sp, #0xc]
  74b4dc: bd406c1f     	ldr	s31, [x0, #0x6c]
  74b4e0: b9400be0     	ldr	w0, [sp, #0x8]
  74b4e4: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  74b4e8: bd17701f     	str	s31, [x0, #0x1770]
  74b4ec: b9400fe0     	ldr	w0, [sp, #0xc]
  74b4f0: bd40701f     	ldr	s31, [x0, #0x70]
  74b4f4: b9400be0     	ldr	w0, [sp, #0x8]
  74b4f8: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  74b4fc: bd17741f     	str	s31, [x0, #0x1774]
  74b500: b9400fe0     	ldr	w0, [sp, #0xc]
  74b504: bd40741f     	ldr	s31, [x0, #0x74]
  74b508: b9400be0     	ldr	w0, [sp, #0x8]
  74b50c: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  74b510: bd17781f     	str	s31, [x0, #0x1778]
  74b514: d503201f     	nop
  74b518: 910043ff     	add	sp, sp, #0x10
  74b51c: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

00a2b58c <HudElem_GetMethod(char**, int*, int*)>:
  a2b58c: d100c3ff     	sub	sp, sp, #0x30
  a2b590: b9000fe0     	str	w0, [sp, #0xc]
  a2b594: b9000be1     	str	w1, [sp, #0x8]
  a2b598: b90007e2     	str	w2, [sp, #0x4]
  a2b59c: b9001fff     	str	wzr, [sp, #0x1c]
  a2b5a0: b90023ff     	str	wzr, [sp, #0x20]
  a2b5a4: 900076c1     	adrp	x1, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  a2b5a8: b943d421     	ldr	w1, [x1, #0x3d4]
  a2b5ac: b94023e0     	ldr	w0, [sp, #0x20]
  a2b5b0: 0b000020     	add	w0, w1, w0
  a2b5b4: 2a0003e0     	mov	w0, w0
  a2b5b8: b9400000     	ldr	w0, [x0]
  a2b5bc: b90027e0     	str	w0, [sp, #0x24]
  a2b5c0: b9400fe0     	ldr	w0, [sp, #0xc]
  a2b5c4: b9400000     	ldr	w0, [x0]
  a2b5c8: b9002fe0     	str	w0, [sp, #0x2c]
  a2b5cc: b9402fe0     	ldr	w0, [sp, #0x2c]
  a2b5d0: 39400000     	ldrb	w0, [x0]
  a2b5d4: 39006be0     	strb	w0, [sp, #0x1a]
  a2b5d8: b94027e0     	ldr	w0, [sp, #0x24]
  a2b5dc: 39400000     	ldrb	w0, [x0]
  a2b5e0: 39406be1     	ldrb	w1, [sp, #0x1a]
  a2b5e4: 6b00003f     	cmp	w1, w0
  a2b5e8: 1a9f27e0     	cset	w0, lo
  a2b5ec: 39006fe0     	strb	w0, [sp, #0x1b]
  a2b5f0: b94027e0     	ldr	w0, [sp, #0x24]
  a2b5f4: 39400000     	ldrb	w0, [x0]
  a2b5f8: 39406be1     	ldrb	w1, [sp, #0x1a]
  a2b5fc: 6b00003f     	cmp	w1, w0
  a2b600: 54000160     	b.eq	0xa2b62c <HudElem_GetMethod(char**, int*, int*)+0xa0>
  a2b604: d503201f     	nop
  a2b608: 14000002     	b	0xa2b610 <HudElem_GetMethod(char**, int*, int*)+0x84>
  a2b60c: d503201f     	nop
  a2b610: 39406fe1     	ldrb	w1, [sp, #0x1b]
  a2b614: 39406fe0     	ldrb	w0, [sp, #0x1b]
  a2b618: 0b000020     	add	w0, w1, w0
  a2b61c: 52800021     	mov	w1, #0x1                // =1
  a2b620: 4b000020     	sub	w0, w1, w0
  a2b624: b9002be0     	str	w0, [sp, #0x28]
  a2b628: 14000022     	b	0xa2b6b0 <HudElem_GetMethod(char**, int*, int*)+0x124>
  a2b62c: 39406be0     	ldrb	w0, [sp, #0x1a]
  a2b630: 7100001f     	cmp	w0, #0x0
  a2b634: 540003a0     	b.eq	0xa2b6a8 <HudElem_GetMethod(char**, int*, int*)+0x11c>
  a2b638: b9402fe0     	ldr	w0, [sp, #0x2c]
  a2b63c: 39400400     	ldrb	w0, [x0, #0x1]
  a2b640: 39006be0     	strb	w0, [sp, #0x1a]
  a2b644: b94027e0     	ldr	w0, [sp, #0x24]
  a2b648: 11000400     	add	w0, w0, #0x1
  a2b64c: 2a0003e0     	mov	w0, w0
  a2b650: 39400000     	ldrb	w0, [x0]
  a2b654: 39406be1     	ldrb	w1, [sp, #0x1a]
  a2b658: 6b00003f     	cmp	w1, w0
  a2b65c: 1a9f27e0     	cset	w0, lo
  a2b660: 39006fe0     	strb	w0, [sp, #0x1b]
  a2b664: b94027e0     	ldr	w0, [sp, #0x24]
  a2b668: 11000400     	add	w0, w0, #0x1
  a2b66c: 2a0003e0     	mov	w0, w0
  a2b670: 39400000     	ldrb	w0, [x0]
  a2b674: 39406be1     	ldrb	w1, [sp, #0x1a]
  a2b678: 6b00003f     	cmp	w1, w0
  a2b67c: 54fffc81     	b.ne	0xa2b60c <HudElem_GetMethod(char**, int*, int*)+0x80>
  a2b680: b9402fe0     	ldr	w0, [sp, #0x2c]
  a2b684: 11000800     	add	w0, w0, #0x2
  a2b688: b9002fe0     	str	w0, [sp, #0x2c]
  a2b68c: b94027e0     	ldr	w0, [sp, #0x24]
  a2b690: 11000800     	add	w0, w0, #0x2
  a2b694: b90027e0     	str	w0, [sp, #0x24]
  a2b698: 39406be0     	ldrb	w0, [sp, #0x1a]
  a2b69c: 7100001f     	cmp	w0, #0x0
  a2b6a0: 54fff961     	b.ne	0xa2b5cc <HudElem_GetMethod(char**, int*, int*)+0x40>
  a2b6a4: 14000002     	b	0xa2b6ac <HudElem_GetMethod(char**, int*, int*)+0x120>
  a2b6a8: d503201f     	nop
  a2b6ac: b9002bff     	str	wzr, [sp, #0x28]
  a2b6b0: b9402be0     	ldr	w0, [sp, #0x28]
  a2b6b4: 7100001f     	cmp	w0, #0x0
  a2b6b8: 54000661     	b.ne	0xa2b784 <HudElem_GetMethod(char**, int*, int*)+0x1f8>
  a2b6bc: 900076c2     	adrp	x2, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  a2b6c0: b943d442     	ldr	w2, [x2, #0x3d4]
  a2b6c4: b9401fe1     	ldr	w1, [sp, #0x1c]
  a2b6c8: 2a0103e0     	mov	w0, w1
  a2b6cc: 531f7800     	lsl	w0, w0, #1
  a2b6d0: 0b010000     	add	w0, w0, w1
  a2b6d4: 531d7000     	lsl	w0, w0, #3
  a2b6d8: 93407c00     	sxtw	x0, w0
  a2b6dc: 8b000040     	add	x0, x2, x0
  a2b6e0: b9400800     	ldr	w0, [x0, #0x8]
  a2b6e4: b9002be0     	str	w0, [sp, #0x28]
  a2b6e8: 900076c2     	adrp	x2, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  a2b6ec: b943d442     	ldr	w2, [x2, #0x3d4]
  a2b6f0: b9401fe1     	ldr	w1, [sp, #0x1c]
  a2b6f4: 2a0103e0     	mov	w0, w1
  a2b6f8: 531f7800     	lsl	w0, w0, #1
  a2b6fc: 0b010000     	add	w0, w0, w1
  a2b700: 531d7000     	lsl	w0, w0, #3
  a2b704: 93407c00     	sxtw	x0, w0
  a2b708: b8606841     	ldr	w1, [x2, x0]
  a2b70c: b9400fe0     	ldr	w0, [sp, #0xc]
  a2b710: b9000001     	str	w1, [x0]
  a2b714: b9400be0     	ldr	w0, [sp, #0x8]
  a2b718: b9402be1     	ldr	w1, [sp, #0x28]
  a2b71c: b9000001     	str	w1, [x0]
  a2b720: 900076c2     	adrp	x2, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  a2b724: b943d442     	ldr	w2, [x2, #0x3d4]
  a2b728: b9401fe1     	ldr	w1, [sp, #0x1c]
  a2b72c: 2a0103e0     	mov	w0, w1
  a2b730: 531f7800     	lsl	w0, w0, #1
  a2b734: 0b010000     	add	w0, w0, w1
  a2b738: 531d7000     	lsl	w0, w0, #3
  a2b73c: 11004000     	add	w0, w0, #0x10
  a2b740: 93407c00     	sxtw	x0, w0
  a2b744: b8606840     	ldr	w0, [x2, x0]
  a2b748: b90017e0     	str	w0, [sp, #0x14]
  a2b74c: 900076c2     	adrp	x2, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  a2b750: b943d442     	ldr	w2, [x2, #0x3d4]
  a2b754: b9401fe1     	ldr	w1, [sp, #0x1c]
  a2b758: 2a0103e0     	mov	w0, w1
  a2b75c: 531f7800     	lsl	w0, w0, #1
  a2b760: 0b010000     	add	w0, w0, w1
  a2b764: 531d7000     	lsl	w0, w0, #3
  a2b768: 93407c00     	sxtw	x0, w0
  a2b76c: 8b000040     	add	x0, x2, x0
  a2b770: b9400c01     	ldr	w1, [x0, #0xc]
  a2b774: b94007e0     	ldr	w0, [sp, #0x4]
  a2b778: b9000001     	str	w1, [x0]
  a2b77c: b94017e0     	ldr	w0, [sp, #0x14]
  a2b780: 1400000b     	b	0xa2b7ac <HudElem_GetMethod(char**, int*, int*)+0x220>
  a2b784: b94023e0     	ldr	w0, [sp, #0x20]
  a2b788: 11006000     	add	w0, w0, #0x18
  a2b78c: b90023e0     	str	w0, [sp, #0x20]
  a2b790: b9401fe0     	ldr	w0, [sp, #0x1c]
  a2b794: 11000400     	add	w0, w0, #0x1
  a2b798: b9001fe0     	str	w0, [sp, #0x1c]
  a2b79c: b94023e0     	ldr	w0, [sp, #0x20]
  a2b7a0: 710adc1f     	cmp	w0, #0x2b7
  a2b7a4: 54fff009     	b.ls	0xa2b5a4 <HudElem_GetMethod(char**, int*, int*)+0x18>
  a2b7a8: d2800000     	mov	x0, #0x0                // =0
  a2b7ac: 9100c3ff     	add	sp, sp, #0x30
  a2b7b0: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

008719a8 <PlayerCmd_HasPerk(scr_entref_t)>:
  8719a8: a9bc7bfd     	stp	x29, x30, [sp, #-0x40]!
  8719ac: 910003fd     	mov	x29, sp
  8719b0: f9000fe0     	str	x0, [sp, #0x18]
  8719b4: 910063e0     	add	x0, sp, #0x18
  8719b8: 2a0003e0     	mov	w0, w0
  8719bc: b9400000     	ldr	w0, [x0]
  8719c0: 53107c00     	lsr	w0, w0, #16
  8719c4: 7100001f     	cmp	w0, #0x0
  8719c8: 54000541     	b.ne	0x871a70 <PlayerCmd_HasPerk(scr_entref_t)+0xc8>
  8719cc: 910063e0     	add	x0, sp, #0x18
  8719d0: 2a0003e0     	mov	w0, w0
  8719d4: b9400000     	ldr	w0, [x0]
  8719d8: 12003c00     	and	w0, w0, #0xffff
  8719dc: b90037e0     	str	w0, [sp, #0x34]
  8719e0: b94037e1     	ldr	w1, [sp, #0x34]
  8719e4: 52806380     	mov	w0, #0x31c              // =796
  8719e8: 1b007c21     	mul	w1, w1, w0
  8719ec: d0008480     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  8719f0: b947d400     	ldr	w0, [x0, #0x7d4]
  8719f4: 0b000020     	add	w0, w1, w0
  8719f8: b9003be0     	str	w0, [sp, #0x38]
  8719fc: d0008481     	adrp	x1, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  871a00: b947d421     	ldr	w1, [x1, #0x7d4]
  871a04: b94037e2     	ldr	w2, [sp, #0x34]
  871a08: 52806380     	mov	w0, #0x31c              // =796
  871a0c: 1b007c40     	mul	w0, w2, w0
  871a10: 11054000     	add	w0, w0, #0x150
  871a14: 93407c00     	sxtw	x0, w0
  871a18: 8b000020     	add	x0, x1, x0
  871a1c: b9400400     	ldr	w0, [x0, #0x4]
  871a20: f100001f     	cmp	x0, #0x0
  871a24: 54000421     	b.ne	0x871aa8 <PlayerCmd_HasPerk(scr_entref_t)+0x100>
  871a28: b94037e1     	ldr	w1, [sp, #0x34]
  871a2c: 90004b00     	adrp	x0, 0x11d1000 <NAN+0x138>
  871a30: 113f6000     	add	w0, w0, #0xfd8
  871a34: 9419d0ed     	bl	0xee5de8 <va(char*, ...)>
  871a38: b9003fe0     	str	w0, [sp, #0x3c]
  871a3c: b0008460     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  871a40: b9478c00     	ldr	w0, [x0, #0x78c]
  871a44: 12800001     	mov	w1, #-0x1               // =-1
  871a48: b9000c01     	str	w1, [x0, #0xc]
  871a4c: b9403fe1     	ldr	w1, [sp, #0x3c]
  871a50: 52800000     	mov	w0, #0x0                // =0
  871a54: 97f1a5dc     	bl	0x4db1c4 <Scr_SetErrorMessage(int, char*)>
  871a58: 900084a0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  871a5c: b94c0c00     	ldr	w0, [x0, #0xc0c]
  871a60: 3900581f     	strb	wzr, [x0, #0x16]
  871a64: 52800000     	mov	w0, #0x0                // =0
  871a68: 97f17162     	bl	0x4cdff0 <Scr_ErrorInternal(int)>
  871a6c: 1400000f     	b	0x871aa8 <PlayerCmd_HasPerk(scr_entref_t)+0x100>
  871a70: b0008460     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  871a74: b9478c00     	ldr	w0, [x0, #0x78c]
  871a78: 12800001     	mov	w1, #-0x1               // =-1
  871a7c: b9000c01     	str	w1, [x0, #0xc]
  871a80: 90004b00     	adrp	x0, 0x11d1000 <NAN+0x138>
  871a84: 113fe001     	add	w1, w0, #0xff8
  871a88: 52800000     	mov	w0, #0x0                // =0
  871a8c: 97f1a5ce     	bl	0x4db1c4 <Scr_SetErrorMessage(int, char*)>
  871a90: 900084a0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  871a94: b94c0c00     	ldr	w0, [x0, #0xc0c]
  871a98: 3900581f     	strb	wzr, [x0, #0x16]
  871a9c: 52800000     	mov	w0, #0x0                // =0
  871aa0: 97f17154     	bl	0x4cdff0 <Scr_ErrorInternal(int)>
  871aa4: b9003bff     	str	wzr, [sp, #0x38]
  871aa8: 52800001     	mov	w1, #0x0                // =0
  871aac: 52800000     	mov	w0, #0x0                // =0
  871ab0: 9402c002     	bl	0x921ab8 <Scr_GetConstString(int, unsigned int)>
  871ab4: b90037e0     	str	w0, [sp, #0x34]
  871ab8: b94037e0     	ldr	w0, [sp, #0x34]
  871abc: 7100001f     	cmp	w0, #0x0
  871ac0: 54000061     	b.ne	0x871acc <PlayerCmd_HasPerk(scr_entref_t)+0x124>
  871ac4: b9003fff     	str	wzr, [sp, #0x3c]
  871ac8: 1400000d     	b	0x871afc <PlayerCmd_HasPerk(scr_entref_t)+0x154>
  871acc: d0008480     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  871ad0: b945d800     	ldr	w0, [x0, #0x5d8]
  871ad4: b9400002     	ldr	w2, [x0]
  871ad8: b94037e1     	ldr	w1, [sp, #0x34]
  871adc: 2a0103e0     	mov	w0, w1
  871ae0: 531f7800     	lsl	w0, w0, #1
  871ae4: 0b010000     	add	w0, w0, w1
  871ae8: 531d7000     	lsl	w0, w0, #3
  871aec: 11001000     	add	w0, w0, #0x4
  871af0: 2a0203e1     	mov	w1, w2
  871af4: 0b010000     	add	w0, w0, w1
  871af8: b9003fe0     	str	w0, [sp, #0x3c]
  871afc: b9403fe0     	ldr	w0, [sp, #0x3c]
  871b00: 97e92b52     	bl	0x2bc848 <BG_GetPerkIndexForName(char*)>
  871b04: b90037e0     	str	w0, [sp, #0x34]
  871b08: b94037e0     	ldr	w0, [sp, #0x34]
  871b0c: 7100fc1f     	cmp	w0, #0x3f
  871b10: 540001c1     	b.ne	0x871b48 <PlayerCmd_HasPerk(scr_entref_t)+0x1a0>
  871b14: b9403fe1     	ldr	w1, [sp, #0x3c]
  871b18: b0004b00     	adrp	x0, 0x11d2000 <NAN+0x30>
  871b1c: 11052000     	add	w0, w0, #0x148
  871b20: 9419d0b2     	bl	0xee5de8 <va(char*, ...)>
  871b24: b9003fe0     	str	w0, [sp, #0x3c]
  871b28: b9403fe1     	ldr	w1, [sp, #0x3c]
  871b2c: 52800000     	mov	w0, #0x0                // =0
  871b30: 97f1a5a5     	bl	0x4db1c4 <Scr_SetErrorMessage(int, char*)>
  871b34: 900084a0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  871b38: b94c0c00     	ldr	w0, [x0, #0xc0c]
  871b3c: 3900581f     	strb	wzr, [x0, #0x16]
  871b40: 52800000     	mov	w0, #0x0                // =0
  871b44: 97f1712b     	bl	0x4cdff0 <Scr_ErrorInternal(int)>
  871b48: b94037e0     	ldr	w0, [sp, #0x34]
  871b4c: 12001c00     	and	w0, w0, #0xff
  871b50: 12001000     	and	w0, w0, #0x1f
  871b54: 52800021     	mov	w1, #0x1                // =1
  871b58: 1ac02020     	lsl	w0, w1, w0
  871b5c: 2a0003e2     	mov	w2, w0
  871b60: b9403be0     	ldr	w0, [sp, #0x38]
  871b64: b9415401     	ldr	w1, [x0, #0x154]
  871b68: b94037e0     	ldr	w0, [sp, #0x34]
  871b6c: 13057c00     	asr	w0, w0, #5
  871b70: 11054000     	add	w0, w0, #0x150
  871b74: 531e7400     	lsl	w0, w0, #2
  871b78: 93407c00     	sxtw	x0, w0
  871b7c: 8b000020     	add	x0, x1, x0
  871b80: b9400800     	ldr	w0, [x0, #0x8]
  871b84: 0a000040     	and	w0, w2, w0
  871b88: 7100001f     	cmp	w0, #0x0
  871b8c: 540000a0     	b.eq	0x871ba0 <PlayerCmd_HasPerk(scr_entref_t)+0x1f8>
  871b90: 52800021     	mov	w1, #0x1                // =1
  871b94: 52800000     	mov	w0, #0x0                // =0
  871b98: 97e4d8df     	bl	0x1a7f14 <void Scr_AddInt<scriptInstance_t__enumerators, int>(scriptInstance_t__enumerators, int)>
  871b9c: 1400000e     	b	0x871bd4 <PlayerCmd_HasPerk(scr_entref_t)+0x22c>
  871ba0: b9403be0     	ldr	w0, [sp, #0x38]
  871ba4: b9415400     	ldr	w0, [x0, #0x154]
  871ba8: 97e9a9c4     	bl	0x2dc2b8 <BG_GetViewmodelWeaponIndex(playerState_s*)>
  871bac: b9002be0     	str	w0, [sp, #0x28]
  871bb0: b94037e1     	ldr	w1, [sp, #0x34]
  871bb4: b9402be0     	ldr	w0, [sp, #0x28]
  871bb8: 97e92b5e     	bl	0x2bc930 <BG_WeaponHasPerk(Weapon, unsigned int)>
  871bbc: 3900cfe0     	strb	w0, [sp, #0x33]
  871bc0: 3940cfe0     	ldrb	w0, [sp, #0x33]
  871bc4: 2a0003e1     	mov	w1, w0
  871bc8: 52800000     	mov	w0, #0x0                // =0
  871bcc: 97e4d8eb     	bl	0x1a7f78 <void Scr_AddInt<scriptInstance_t__enumerators, unsigned int>(scriptInstance_t__enumerators, unsigned int)>
  871bd0: d503201f     	nop
  871bd4: a8c47bfd     	ldp	x29, x30, [sp], #0x40
  871bd8: d65f03c0     	ret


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

006414c4 <ClientScr_SetDowns(gclient_t*, client_fields_s*)>:
  6414c4: a9bd7bfd     	stp	x29, x30, [sp, #-0x30]!
  6414c8: 910003fd     	mov	x29, sp
  6414cc: b9001fe0     	str	w0, [sp, #0x1c]
  6414d0: b9001be1     	str	w1, [sp, #0x18]
  6414d4: 52800001     	mov	w1, #0x0                // =0
  6414d8: 52800000     	mov	w0, #0x0                // =0
  6414dc: 940b83fb     	bl	0x9224c8 <Scr_GetInt(int, unsigned int)>
  6414e0: b90027e0     	str	w0, [sp, #0x24]
  6414e4: b9401fe0     	ldr	w0, [sp, #0x1c]
  6414e8: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  6414ec: b94027e1     	ldr	w1, [sp, #0x24]
  6414f0: b9167001     	str	w1, [x0, #0x1670]
  6414f4: b9002bff     	str	wzr, [sp, #0x28]
  6414f8: 90009621     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  6414fc: b94e5821     	ldr	w1, [x1, #0xe58]
  641500: 5285fb80     	mov	w0, #0x2fdc             // =12252
  641504: 0b000020     	add	w0, w1, w0
  641508: b9002fe0     	str	w0, [sp, #0x2c]
  64150c: b9402fe0     	ldr	w0, [sp, #0x2c]
  641510: b9400000     	ldr	w0, [x0]
  641514: 71004c1f     	cmp	w0, #0x13
  641518: 540002c1     	b.ne	0x641570 <ClientScr_SetDowns(gclient_t*, client_fields_s*)+0xac>
  64151c: b9402be0     	ldr	w0, [sp, #0x28]
  641520: 7100001f     	cmp	w0, #0x0
  641524: 5400014b     	b.lt	0x64154c <ClientScr_SetDowns(gclient_t*, client_fields_s*)+0x88>
  641528: b9401fe1     	ldr	w1, [sp, #0x1c]
  64152c: b9402be2     	ldr	w2, [sp, #0x28]
  641530: 5282af00     	mov	w0, #0x1578             // =5496
  641534: 0b000040     	add	w0, w2, w0
  641538: 531e7400     	lsl	w0, w0, #2
  64153c: 93407c00     	sxtw	x0, w0
  641540: 8b000020     	add	x0, x1, x0
  641544: b94027e1     	ldr	w1, [sp, #0x24]
  641548: b9000c01     	str	w1, [x0, #0xc]
  64154c: b9402be0     	ldr	w0, [sp, #0x28]
  641550: 7100001f     	cmp	w0, #0x0
  641554: 54000041     	b.ne	0x64155c <ClientScr_SetDowns(gclient_t*, client_fields_s*)+0x98>
  641558: 940fbedd     	bl	0xa310cc <CalculateRanks()>
  64155c: b9401fe0     	ldr	w0, [sp, #0x1c]
  641560: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  641564: b94027e1     	ldr	w1, [sp, #0x24]
  641568: b9160001     	str	w1, [x0, #0x1600]
  64156c: 14000013     	b	0x6415b8 <ClientScr_SetDowns(gclient_t*, client_fields_s*)+0xf4>
  641570: b9402fe0     	ldr	w0, [sp, #0x2c]
  641574: 11001000     	add	w0, w0, #0x4
  641578: b9002fe0     	str	w0, [sp, #0x2c]
  64157c: b9402be0     	ldr	w0, [sp, #0x28]
  641580: 11000400     	add	w0, w0, #0x1
  641584: b9002be0     	str	w0, [sp, #0x28]
  641588: b9402fe1     	ldr	w1, [sp, #0x2c]
  64158c: 90009622     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  641590: b94e5842     	ldr	w2, [x2, #0xe58]
  641594: 5285fe00     	mov	w0, #0x2ff0             // =12272
  641598: 0b000040     	add	w0, w2, w0
  64159c: 6b00003f     	cmp	w1, w0
  6415a0: 54fffb6b     	b.lt	0x64150c <ClientScr_SetDowns(gclient_t*, client_fields_s*)+0x48>
  6415a4: b9401fe0     	ldr	w0, [sp, #0x1c]
  6415a8: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  6415ac: b94027e1     	ldr	w1, [sp, #0x24]
  6415b0: b9160001     	str	w1, [x0, #0x1600]
  6415b4: d503201f     	nop
  6415b8: a8c37bfd     	ldp	x29, x30, [sp], #0x30
  6415bc: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

00641d14 <ClientScr_SetKills(gclient_t*, client_fields_s*)>:
  641d14: a9bd7bfd     	stp	x29, x30, [sp, #-0x30]!
  641d18: 910003fd     	mov	x29, sp
  641d1c: b9001fe0     	str	w0, [sp, #0x1c]
  641d20: b9001be1     	str	w1, [sp, #0x18]
  641d24: 52800001     	mov	w1, #0x0                // =0
  641d28: 52800000     	mov	w0, #0x0                // =0
  641d2c: 940b81e7     	bl	0x9224c8 <Scr_GetInt(int, unsigned int)>
  641d30: b90027e0     	str	w0, [sp, #0x24]
  641d34: b9401fe0     	ldr	w0, [sp, #0x1c]
  641d38: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  641d3c: b94027e1     	ldr	w1, [sp, #0x24]
  641d40: b9163001     	str	w1, [x0, #0x1630]
  641d44: b9002bff     	str	wzr, [sp, #0x28]
  641d48: 90009621     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  641d4c: b94e5821     	ldr	w1, [x1, #0xe58]
  641d50: 5285fb80     	mov	w0, #0x2fdc             // =12252
  641d54: 0b000020     	add	w0, w1, w0
  641d58: b9002fe0     	str	w0, [sp, #0x2c]
  641d5c: b9402fe0     	ldr	w0, [sp, #0x2c]
  641d60: b9400000     	ldr	w0, [x0]
  641d64: 71000c1f     	cmp	w0, #0x3
  641d68: 540002c1     	b.ne	0x641dc0 <ClientScr_SetKills(gclient_t*, client_fields_s*)+0xac>
  641d6c: b9402be0     	ldr	w0, [sp, #0x28]
  641d70: 7100001f     	cmp	w0, #0x0
  641d74: 5400014b     	b.lt	0x641d9c <ClientScr_SetKills(gclient_t*, client_fields_s*)+0x88>
  641d78: b9401fe1     	ldr	w1, [sp, #0x1c]
  641d7c: b9402be2     	ldr	w2, [sp, #0x28]
  641d80: 5282af00     	mov	w0, #0x1578             // =5496
  641d84: 0b000040     	add	w0, w2, w0
  641d88: 531e7400     	lsl	w0, w0, #2
  641d8c: 93407c00     	sxtw	x0, w0
  641d90: 8b000020     	add	x0, x1, x0
  641d94: b94027e1     	ldr	w1, [sp, #0x24]
  641d98: b9000c01     	str	w1, [x0, #0xc]
  641d9c: b9402be0     	ldr	w0, [sp, #0x28]
  641da0: 7100001f     	cmp	w0, #0x0
  641da4: 54000041     	b.ne	0x641dac <ClientScr_SetKills(gclient_t*, client_fields_s*)+0x98>
  641da8: 940fbcc9     	bl	0xa310cc <CalculateRanks()>
  641dac: b9401fe0     	ldr	w0, [sp, #0x1c]
  641db0: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  641db4: b94027e1     	ldr	w1, [sp, #0x24]
  641db8: b915dc01     	str	w1, [x0, #0x15dc]
  641dbc: 14000013     	b	0x641e08 <ClientScr_SetKills(gclient_t*, client_fields_s*)+0xf4>
  641dc0: b9402fe0     	ldr	w0, [sp, #0x2c]
  641dc4: 11001000     	add	w0, w0, #0x4
  641dc8: b9002fe0     	str	w0, [sp, #0x2c]
  641dcc: b9402be0     	ldr	w0, [sp, #0x28]
  641dd0: 11000400     	add	w0, w0, #0x1
  641dd4: b9002be0     	str	w0, [sp, #0x28]
  641dd8: b9402fe1     	ldr	w1, [sp, #0x2c]
  641ddc: 90009622     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  641de0: b94e5842     	ldr	w2, [x2, #0xe58]
  641de4: 5285fe00     	mov	w0, #0x2ff0             // =12272
  641de8: 0b000040     	add	w0, w2, w0
  641dec: 6b00003f     	cmp	w1, w0
  641df0: 54fffb6b     	b.lt	0x641d5c <ClientScr_SetKills(gclient_t*, client_fields_s*)+0x48>
  641df4: b9401fe0     	ldr	w0, [sp, #0x1c]
  641df8: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  641dfc: b94027e1     	ldr	w1, [sp, #0x24]
  641e00: b915dc01     	str	w1, [x0, #0x15dc]
  641e04: d503201f     	nop
  641e08: a8c37bfd     	ldp	x29, x30, [sp], #0x30
  641e0c: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

006424c4 <ClientScr_SetScore(gclient_t*, client_fields_s*)>:
  6424c4: a9bd7bfd     	stp	x29, x30, [sp, #-0x30]!
  6424c8: 910003fd     	mov	x29, sp
  6424cc: b9001fe0     	str	w0, [sp, #0x1c]
  6424d0: b9001be1     	str	w1, [sp, #0x18]
  6424d4: 52800001     	mov	w1, #0x0                // =0
  6424d8: 52800000     	mov	w0, #0x0                // =0
  6424dc: 940b7ffb     	bl	0x9224c8 <Scr_GetInt(int, unsigned int)>
  6424e0: b90027e0     	str	w0, [sp, #0x24]
  6424e4: b94027e0     	ldr	w0, [sp, #0x24]
  6424e8: 528ccce1     	mov	w1, #0x6667             // =26215
  6424ec: 72acccc1     	movk	w1, #0x6666, lsl #16
  6424f0: 9b217c01     	smull	x1, w0, w1
  6424f4: d360fc21     	lsr	x1, x1, #32
  6424f8: 13027c21     	asr	w1, w1, #2
  6424fc: 131f7c00     	asr	w0, w0, #31
  642500: 4b000021     	sub	w1, w1, w0
  642504: 2a0103e0     	mov	w0, w1
  642508: 531e7400     	lsl	w0, w0, #2
  64250c: 0b010000     	add	w0, w0, w1
  642510: 531f7800     	lsl	w0, w0, #1
  642514: b9002fe0     	str	w0, [sp, #0x2c]
  642518: b94027e0     	ldr	w0, [sp, #0x24]
  64251c: b9402fe1     	ldr	w1, [sp, #0x2c]
  642520: 6b00003f     	cmp	w1, w0
  642524: 5400008a     	b.ge	0x642534 <ClientScr_SetScore(gclient_t*, client_fields_s*)+0x70>
  642528: b9402fe0     	ldr	w0, [sp, #0x2c]
  64252c: 11002800     	add	w0, w0, #0xa
  642530: b9002fe0     	str	w0, [sp, #0x2c]
  642534: f00095e0     	adrp	x0, 0x1901000 <_GLOBAL_OFFSET_TABLE_+0x4a98>
  642538: b9419000     	ldr	w0, [x0, #0x190]
  64253c: b9400000     	ldr	w0, [x0]
  642540: 12001c00     	and	w0, w0, #0xff
  642544: 53047c00     	lsr	w0, w0, #4
  642548: 12001c00     	and	w0, w0, #0xff
  64254c: 12000000     	and	w0, w0, #0x1
  642550: 3900abe0     	strb	w0, [sp, #0x2a]
  642554: f0009600     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  642558: b94e5800     	ldr	w0, [x0, #0xe58]
  64255c: b9400003     	ldr	w3, [x0]
  642560: b9401fe0     	ldr	w0, [sp, #0x1c]
  642564: f0009601     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  642568: b94e5821     	ldr	w1, [x1, #0xe58]
  64256c: b9400021     	ldr	w1, [x1]
  642570: 4b010000     	sub	w0, w0, w1
  642574: 529680e1     	mov	w1, #0xb407             // =46087
  642578: 72a2e861     	movk	w1, #0x1743, lsl #16
  64257c: 9b217c01     	smull	x1, w0, w1
  642580: d360fc21     	lsr	x1, x1, #32
  642584: 130b7c21     	asr	w1, w1, #11
  642588: 131f7c00     	asr	w0, w0, #31
  64258c: 4b000022     	sub	w2, w1, w0
  642590: b0009601     	adrp	x1, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  642594: b947d421     	ldr	w1, [x1, #0x7d4]
  642598: 52806380     	mov	w0, #0x31c              // =796
  64259c: 1b007c40     	mul	w0, w2, w0
  6425a0: 93407c00     	sxtw	x0, w0
  6425a4: b8606820     	ldr	w0, [x1, x0]
  6425a8: 2a0003e1     	mov	w1, w0
  6425ac: 528b0100     	mov	w0, #0x5808             // =22536
  6425b0: 1b007c20     	mul	w0, w1, w0
  6425b4: 2a0303e1     	mov	w1, w3
  6425b8: 0b010000     	add	w0, w0, w1
  6425bc: 2a0003e1     	mov	w1, w0
  6425c0: b9402fe0     	ldr	w0, [sp, #0x2c]
  6425c4: 528ccce2     	mov	w2, #0x6667             // =26215
  6425c8: 72acccc2     	movk	w2, #0x6666, lsl #16
  6425cc: 9b227c02     	smull	x2, w0, w2
  6425d0: d360fc42     	lsr	x2, x2, #32
  6425d4: 13027c42     	asr	w2, w2, #2
  6425d8: 131f7c00     	asr	w0, w0, #31
  6425dc: 4b000042     	sub	w2, w2, w0
  6425e0: 91401020     	add	x0, x1, #0x4, lsl #12   // =0x4000
  6425e4: b915d802     	str	w2, [x0, #0x15d8]
  6425e8: b94027e0     	ldr	w0, [sp, #0x24]
  6425ec: 7100001f     	cmp	w0, #0x0
  6425f0: 540002ea     	b.ge	0x64264c <ClientScr_SetScore(gclient_t*, client_fields_s*)+0x188>
  6425f4: 3940abe0     	ldrb	w0, [sp, #0x2a]
  6425f8: 12000000     	and	w0, w0, #0x1
  6425fc: 7100001f     	cmp	w0, #0x0
  642600: 540000a0     	b.eq	0x642614 <ClientScr_SetScore(gclient_t*, client_fields_s*)+0x150>
  642604: 52884800     	mov	w0, #0x4240             // =16960
  642608: 72a001e0     	movk	w0, #0xf, lsl #16
  64260c: b9002fe0     	str	w0, [sp, #0x2c]
  642610: 14000003     	b	0x64261c <ClientScr_SetScore(gclient_t*, client_fields_s*)+0x158>
  642614: 528ea600     	mov	w0, #0x7530             // =30000
  642618: b9002fe0     	str	w0, [sp, #0x2c]
  64261c: b9402fe0     	ldr	w0, [sp, #0x2c]
  642620: 4b0003e0     	neg	w0, w0
  642624: b90023e0     	str	w0, [sp, #0x20]
  642628: 910083e1     	add	x1, sp, #0x20
  64262c: 910093e0     	add	x0, sp, #0x24
  642630: 97f7ff20     	bl	0x4422b0 <bool SBORROW4<int, int>(int const&, int const&)>
  642634: 3900afe0     	strb	w0, [sp, #0x2b]
  642638: b94027e0     	ldr	w0, [sp, #0x24]
  64263c: b9402fe1     	ldr	w1, [sp, #0x2c]
  642640: 0b000020     	add	w0, w1, w0
  642644: b9002fe0     	str	w0, [sp, #0x2c]
  642648: 14000012     	b	0x642690 <ClientScr_SetScore(gclient_t*, client_fields_s*)+0x1cc>
  64264c: 3940abe0     	ldrb	w0, [sp, #0x2a]
  642650: 12000000     	and	w0, w0, #0x1
  642654: 7100001f     	cmp	w0, #0x0
  642658: 54000080     	b.eq	0x642668 <ClientScr_SetScore(gclient_t*, client_fields_s*)+0x1a4>
  64265c: 52884800     	mov	w0, #0x4240             // =16960
  642660: 72a001e0     	movk	w0, #0xf, lsl #16
  642664: 14000002     	b	0x64266c <ClientScr_SetScore(gclient_t*, client_fields_s*)+0x1a8>
  642668: 528ea600     	mov	w0, #0x7530             // =30000
  64266c: b90023e0     	str	w0, [sp, #0x20]
  642670: 910093e1     	add	x1, sp, #0x24
  642674: 910083e0     	add	x0, sp, #0x20
  642678: 97f7ff0e     	bl	0x4422b0 <bool SBORROW4<int, int>(int const&, int const&)>
  64267c: 3900afe0     	strb	w0, [sp, #0x2b]
  642680: b94023e1     	ldr	w1, [sp, #0x20]
  642684: b94027e0     	ldr	w0, [sp, #0x24]
  642688: 4b000020     	sub	w0, w1, w0
  64268c: b9002fe0     	str	w0, [sp, #0x2c]
  642690: 3940afe0     	ldrb	w0, [sp, #0x2b]
  642694: b9402fe1     	ldr	w1, [sp, #0x2c]
  642698: 531f7c21     	lsr	w1, w1, #31
  64269c: 12001c21     	and	w1, w1, #0xff
  6426a0: 6b01001f     	cmp	w0, w1
  6426a4: 54000060     	b.eq	0x6426b0 <ClientScr_SetScore(gclient_t*, client_fields_s*)+0x1ec>
  6426a8: b94023e0     	ldr	w0, [sp, #0x20]
  6426ac: b90027e0     	str	w0, [sp, #0x24]
  6426b0: b94027e1     	ldr	w1, [sp, #0x24]
  6426b4: b9401fe0     	ldr	w0, [sp, #0x1c]
  6426b8: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  6426bc: b915d801     	str	w1, [x0, #0x15d8]
  6426c0: 940fba83     	bl	0xa310cc <CalculateRanks()>
  6426c4: d503201f     	nop
  6426c8: a8c37bfd     	ldp	x29, x30, [sp], #0x30
  6426cc: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

00a7368c <Scr_GetEntityField(int, int)>:
  a7368c: a9bc7bfd     	stp	x29, x30, [sp, #-0x40]!
  a73690: 910003fd     	mov	x29, sp
  a73694: b9001fe0     	str	w0, [sp, #0x1c]
  a73698: b9001be1     	str	w1, [sp, #0x18]
  a7369c: b9401be0     	ldr	w0, [sp, #0x18]
  a736a0: 12130800     	and	w0, w0, #0xe000
  a736a4: b90033e0     	str	w0, [sp, #0x30]
  a736a8: b9401fe1     	ldr	w1, [sp, #0x1c]
  a736ac: 52806380     	mov	w0, #0x31c              // =796
  a736b0: 1b007c21     	mul	w1, w1, w0
  a736b4: 90007480     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  a736b8: b947d400     	ldr	w0, [x0, #0x7d4]
  a736bc: 0b000020     	add	w0, w1, w0
  a736c0: b90037e0     	str	w0, [sp, #0x34]
  a736c4: b94033e0     	ldr	w0, [sp, #0x30]
  a736c8: 7140101f     	cmp	w0, #0x4, lsl #12       // =0x4000
  a736cc: 540002e1     	b.ne	0xa73728 <Scr_GetEntityField(int, int)+0x9c>
  a736d0: 90007481     	adrp	x1, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  a736d4: b947d421     	ldr	w1, [x1, #0x7d4]
  a736d8: b9401fe2     	ldr	w2, [sp, #0x1c]
  a736dc: 52806380     	mov	w0, #0x31c              // =796
  a736e0: 1b007c40     	mul	w0, w2, w0
  a736e4: 11054000     	add	w0, w0, #0x150
  a736e8: 93407c00     	sxtw	x0, w0
  a736ec: 8b000020     	add	x0, x1, x0
  a736f0: b9400800     	ldr	w0, [x0, #0x8]
  a736f4: b90037e0     	str	w0, [sp, #0x34]
  a736f8: b94037e0     	ldr	w0, [sp, #0x34]
  a736fc: 7100001f     	cmp	w0, #0x0
  a73700: 54001e40     	b.eq	0xa73ac8 <Scr_GetEntityField(int, int)+0x43c>
  a73704: b9401be0     	ldr	w0, [sp, #0x18]
  a73708: 12107001     	and	w1, w0, #0xffff1fff
  a7370c: 52800380     	mov	w0, #0x1c               // =28
  a73710: 1b007c21     	mul	w1, w1, w0
  a73714: b0007440     	adrp	x0, 0x18fc000 <LUI_UIElementMethods_S7INIT_fallback+0x3e8>
  a73718: b9488400     	ldr	w0, [x0, #0x884]
  a7371c: 0b000020     	add	w0, w1, w0
  a73720: b9003fe0     	str	w0, [sp, #0x3c]
  a73724: 140000d0     	b	0xa73a64 <Scr_GetEntityField(int, int)+0x3d8>
  a73728: b94033e0     	ldr	w0, [sp, #0x30]
  a7372c: 7140081f     	cmp	w0, #0x2, lsl #12       // =0x2000
  a73730: 54001700     	b.eq	0xa73a10 <Scr_GetEntityField(int, int)+0x384>
  a73734: b94033e0     	ldr	w0, [sp, #0x30]
  a73738: 7140181f     	cmp	w0, #0x6, lsl #12       // =0x6000
  a7373c: 54000f00     	b.eq	0xa7391c <Scr_GetEntityField(int, int)+0x290>
  a73740: b94033e0     	ldr	w0, [sp, #0x30]
  a73744: 7140201f     	cmp	w0, #0x8, lsl #12       // =0x8000
  a73748: 54000b61     	b.ne	0xa738b4 <Scr_GetEntityField(int, int)+0x228>
  a7374c: 90007481     	adrp	x1, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  a73750: b947d421     	ldr	w1, [x1, #0x7d4]
  a73754: b9401fe2     	ldr	w2, [sp, #0x1c]
  a73758: 52806380     	mov	w0, #0x31c              // =796
  a7375c: 1b007c40     	mul	w0, w2, w0
  a73760: 11034000     	add	w0, w0, #0xd0
  a73764: 93407c00     	sxtw	x0, w0
  a73768: 8b000020     	add	x0, x1, x0
  a7376c: 79401000     	ldrh	w0, [x0, #0x8]
  a73770: 79005fe0     	strh	w0, [sp, #0x2e]
  a73774: 79c05fe0     	ldrsh	w0, [sp, #0x2e]
  a73778: 7100381f     	cmp	w0, #0xe
  a7377c: 54000140     	b.eq	0xa737a4 <Scr_GetEntityField(int, int)+0x118>
  a73780: 79c05fe0     	ldrsh	w0, [sp, #0x2e]
  a73784: 7100301f     	cmp	w0, #0xc
  a73788: 540000e0     	b.eq	0xa737a4 <Scr_GetEntityField(int, int)+0x118>
  a7378c: 79c05fe0     	ldrsh	w0, [sp, #0x2e]
  a73790: 7100341f     	cmp	w0, #0xd
  a73794: 54000080     	b.eq	0xa737a4 <Scr_GetEntityField(int, int)+0x118>
  a73798: 79c05fe0     	ldrsh	w0, [sp, #0x2e]
  a7379c: 71003c1f     	cmp	w0, #0xf
  a737a0: 54001981     	b.ne	0xa73ad0 <Scr_GetEntityField(int, int)+0x444>
  a737a4: b9401be0     	ldr	w0, [sp, #0x18]
  a737a8: 12107000     	and	w0, w0, #0xffff1fff
  a737ac: b90033e0     	str	w0, [sp, #0x30]
  a737b0: b94033e0     	ldr	w0, [sp, #0x30]
  a737b4: 531b6801     	lsl	w1, w0, #5
  a737b8: d0007480     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a737bc: b94bc000     	ldr	w0, [x0, #0xbc0]
  a737c0: 0b000020     	add	w0, w1, w0
  a737c4: b9003fe0     	str	w0, [sp, #0x3c]
  a737c8: d0007481     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a737cc: b94bc021     	ldr	w1, [x1, #0xbc0]
  a737d0: b94033e0     	ldr	w0, [sp, #0x30]
  a737d4: 531b6800     	lsl	w0, w0, #5
  a737d8: 11004000     	add	w0, w0, #0x10
  a737dc: 93407c00     	sxtw	x0, w0
  a737e0: 8b000020     	add	x0, x1, x0
  a737e4: b9400c00     	ldr	w0, [x0, #0xc]
  a737e8: b9003be0     	str	w0, [sp, #0x38]
  a737ec: b9403be0     	ldr	w0, [sp, #0x38]
  a737f0: 7100001f     	cmp	w0, #0x0
  a737f4: 54001561     	b.ne	0xa73aa0 <Scr_GetEntityField(int, int)+0x414>
  a737f8: 90007481     	adrp	x1, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  a737fc: b947d421     	ldr	w1, [x1, #0x7d4]
  a73800: b9401fe2     	ldr	w2, [sp, #0x1c]
  a73804: 52806380     	mov	w0, #0x31c              // =796
  a73808: 1b007c40     	mul	w0, w2, w0
  a7380c: 11058000     	add	w0, w0, #0x160
  a73810: 93407c00     	sxtw	x0, w0
  a73814: 8b000020     	add	x0, x1, x0
  a73818: b9400800     	ldr	w0, [x0, #0x8]
  a7381c: f100001f     	cmp	x0, #0x0
  a73820: 54001580     	b.eq	0xa73ad0 <Scr_GetEntityField(int, int)+0x444>
  a73824: 90007481     	adrp	x1, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  a73828: b947d421     	ldr	w1, [x1, #0x7d4]
  a7382c: b9401fe2     	ldr	w2, [sp, #0x1c]
  a73830: 52806380     	mov	w0, #0x31c              // =796
  a73834: 1b007c40     	mul	w0, w2, w0
  a73838: 11058000     	add	w0, w0, #0x160
  a7383c: 93407c00     	sxtw	x0, w0
  a73840: 8b000020     	add	x0, x1, x0
  a73844: b9400805     	ldr	w5, [x0, #0x8]
  a73848: d0007481     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a7384c: b94bc021     	ldr	w1, [x1, #0xbc0]
  a73850: b94033e0     	ldr	w0, [sp, #0x30]
  a73854: 531b6800     	lsl	w0, w0, #5
  a73858: 11004000     	add	w0, w0, #0x10
  a7385c: 93407c00     	sxtw	x0, w0
  a73860: b8606824     	ldr	w4, [x1, x0]
  a73864: d0007481     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a73868: b94bc021     	ldr	w1, [x1, #0xbc0]
  a7386c: b94033e0     	ldr	w0, [sp, #0x30]
  a73870: 531b6800     	lsl	w0, w0, #5
  a73874: 93407c00     	sxtw	x0, w0
  a73878: 8b000020     	add	x0, x1, x0
  a7387c: b9400802     	ldr	w2, [x0, #0x8]
  a73880: d0007481     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a73884: b94bc021     	ldr	w1, [x1, #0xbc0]
  a73888: b94033e0     	ldr	w0, [sp, #0x30]
  a7388c: 531b6800     	lsl	w0, w0, #5
  a73890: 11004000     	add	w0, w0, #0x10
  a73894: 93407c00     	sxtw	x0, w0
  a73898: 8b000020     	add	x0, x1, x0
  a7389c: b9400400     	ldr	w0, [x0, #0x4]
  a738a0: 2a0003e3     	mov	w3, w0
  a738a4: 2a0403e1     	mov	w1, w4
  a738a8: 2a0503e0     	mov	w0, w5
  a738ac: 97fffa31     	bl	0xa72170 <GScr_GetGenericField(unsigned char*, int, int, unsigned int)>
  a738b0: 1400008d     	b	0xa73ae4 <Scr_GetEntityField(int, int)+0x458>
  a738b4: b0007482     	adrp	x2, 0x1904000 <_GLOBAL_OFFSET_TABLE_+0x7a98>
  a738b8: b947cc42     	ldr	w2, [x2, #0x7cc]
  a738bc: b9401be1     	ldr	w1, [sp, #0x18]
  a738c0: 2a0103e0     	mov	w0, w1
  a738c4: 531e7400     	lsl	w0, w0, #2
  a738c8: 0b010000     	add	w0, w0, w1
  a738cc: 531e7400     	lsl	w0, w0, #2
  a738d0: 93407c00     	sxtw	x0, w0
  a738d4: 8b000040     	add	x0, x2, x0
  a738d8: b9400c04     	ldr	w4, [x0, #0xc]
  a738dc: b0007482     	adrp	x2, 0x1904000 <_GLOBAL_OFFSET_TABLE_+0x7a98>
  a738e0: b947cc42     	ldr	w2, [x2, #0x7cc]
  a738e4: b9401be1     	ldr	w1, [sp, #0x18]
  a738e8: 2a0103e0     	mov	w0, w1
  a738ec: 531e7400     	lsl	w0, w0, #2
  a738f0: 0b010000     	add	w0, w0, w1
  a738f4: 531e7400     	lsl	w0, w0, #2
  a738f8: 93407c00     	sxtw	x0, w0
  a738fc: 8b000040     	add	x0, x2, x0
  a73900: b9400400     	ldr	w0, [x0, #0x4]
  a73904: 52800003     	mov	w3, #0x0                // =0
  a73908: 2a0003e2     	mov	w2, w0
  a7390c: 2a0403e1     	mov	w1, w4
  a73910: b94037e0     	ldr	w0, [sp, #0x34]
  a73914: 97dcccc4     	bl	0x1a6c24 <void GScr_GetGenericField<unsigned char*, int, int, int>(unsigned char*, int, int, int)>
  a73918: 1400006e     	b	0xa73ad0 <Scr_GetEntityField(int, int)+0x444>
  a7391c: 90007481     	adrp	x1, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  a73920: b947d421     	ldr	w1, [x1, #0x7d4]
  a73924: b9401fe2     	ldr	w2, [sp, #0x1c]
  a73928: 52806380     	mov	w0, #0x31c              // =796
  a7392c: 1b007c40     	mul	w0, w2, w0
  a73930: 11054000     	add	w0, w0, #0x150
  a73934: 93407c00     	sxtw	x0, w0
  a73938: 8b000020     	add	x0, x1, x0
  a7393c: b9400400     	ldr	w0, [x0, #0x4]
  a73940: b90037e0     	str	w0, [sp, #0x34]
  a73944: b94037e0     	ldr	w0, [sp, #0x34]
  a73948: 7100001f     	cmp	w0, #0x0
  a7394c: 54000c60     	b.eq	0xa73ad8 <Scr_GetEntityField(int, int)+0x44c>
  a73950: b9401be0     	ldr	w0, [sp, #0x18]
  a73954: 12107000     	and	w0, w0, #0xffff1fff
  a73958: b90033e0     	str	w0, [sp, #0x30]
  a7395c: b94033e0     	ldr	w0, [sp, #0x30]
  a73960: 531b6801     	lsl	w1, w0, #5
  a73964: d0007460     	adrp	x0, 0x1901000 <_GLOBAL_OFFSET_TABLE_+0x4a98>
  a73968: b9499400     	ldr	w0, [x0, #0x994]
  a7396c: 0b000020     	add	w0, w1, w0
  a73970: b9003fe0     	str	w0, [sp, #0x3c]
  a73974: d0007461     	adrp	x1, 0x1901000 <_GLOBAL_OFFSET_TABLE_+0x4a98>
  a73978: b9499421     	ldr	w1, [x1, #0x994]
  a7397c: b94033e0     	ldr	w0, [sp, #0x30]
  a73980: 531b6800     	lsl	w0, w0, #5
  a73984: 11004000     	add	w0, w0, #0x10
  a73988: 93407c00     	sxtw	x0, w0
  a7398c: 8b000020     	add	x0, x1, x0
  a73990: b9400c00     	ldr	w0, [x0, #0xc]
  a73994: b9003be0     	str	w0, [sp, #0x38]
  a73998: b9403be0     	ldr	w0, [sp, #0x38]
  a7399c: 7100001f     	cmp	w0, #0x0
  a739a0: 54000841     	b.ne	0xa73aa8 <Scr_GetEntityField(int, int)+0x41c>
  a739a4: d0007461     	adrp	x1, 0x1901000 <_GLOBAL_OFFSET_TABLE_+0x4a98>
  a739a8: b9499421     	ldr	w1, [x1, #0x994]
  a739ac: b94033e0     	ldr	w0, [sp, #0x30]
  a739b0: 531b6800     	lsl	w0, w0, #5
  a739b4: 11004000     	add	w0, w0, #0x10
  a739b8: 93407c00     	sxtw	x0, w0
  a739bc: b8606824     	ldr	w4, [x1, x0]
  a739c0: d0007461     	adrp	x1, 0x1901000 <_GLOBAL_OFFSET_TABLE_+0x4a98>
  a739c4: b9499421     	ldr	w1, [x1, #0x994]
  a739c8: b94033e0     	ldr	w0, [sp, #0x30]
  a739cc: 531b6800     	lsl	w0, w0, #5
  a739d0: 93407c00     	sxtw	x0, w0
  a739d4: 8b000020     	add	x0, x1, x0
  a739d8: b9400802     	ldr	w2, [x0, #0x8]
  a739dc: d0007461     	adrp	x1, 0x1901000 <_GLOBAL_OFFSET_TABLE_+0x4a98>
  a739e0: b9499421     	ldr	w1, [x1, #0x994]
  a739e4: b94033e0     	ldr	w0, [sp, #0x30]
  a739e8: 531b6800     	lsl	w0, w0, #5
  a739ec: 11004000     	add	w0, w0, #0x10
  a739f0: 93407c00     	sxtw	x0, w0
  a739f4: 8b000020     	add	x0, x1, x0
  a739f8: b9400400     	ldr	w0, [x0, #0x4]
  a739fc: 2a0003e3     	mov	w3, w0
  a73a00: 2a0403e1     	mov	w1, w4
  a73a04: b94037e0     	ldr	w0, [sp, #0x34]
  a73a08: 97fff9da     	bl	0xa72170 <GScr_GetGenericField(unsigned char*, int, int, unsigned int)>
  a73a0c: 14000036     	b	0xa73ae4 <Scr_GetEntityField(int, int)+0x458>
  a73a10: 90007481     	adrp	x1, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  a73a14: b947d421     	ldr	w1, [x1, #0x7d4]
  a73a18: b9401fe2     	ldr	w2, [sp, #0x1c]
  a73a1c: 52806380     	mov	w0, #0x31c              // =796
  a73a20: 1b007c40     	mul	w0, w2, w0
  a73a24: 11054000     	add	w0, w0, #0x150
  a73a28: 93407c00     	sxtw	x0, w0
  a73a2c: 8b000020     	add	x0, x1, x0
  a73a30: b9400c00     	ldr	w0, [x0, #0xc]
  a73a34: b90037e0     	str	w0, [sp, #0x34]
  a73a38: b94037e0     	ldr	w0, [sp, #0x34]
  a73a3c: 7100001f     	cmp	w0, #0x0
  a73a40: 54000500     	b.eq	0xa73ae0 <Scr_GetEntityField(int, int)+0x454>
  a73a44: b9401be0     	ldr	w0, [sp, #0x18]
  a73a48: 12107001     	and	w1, w0, #0xffff1fff
  a73a4c: 52800380     	mov	w0, #0x1c               // =28
  a73a50: 1b007c21     	mul	w1, w1, w0
  a73a54: 90007480     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  a73a58: b9493800     	ldr	w0, [x0, #0x938]
  a73a5c: 0b000020     	add	w0, w1, w0
  a73a60: b9003fe0     	str	w0, [sp, #0x3c]
  a73a64: b9403fe0     	ldr	w0, [sp, #0x3c]
  a73a68: b9401800     	ldr	w0, [x0, #0x18]
  a73a6c: b9003be0     	str	w0, [sp, #0x38]
  a73a70: b9403be0     	ldr	w0, [sp, #0x38]
  a73a74: 7100001f     	cmp	w0, #0x0
  a73a78: 540001c1     	b.ne	0xa73ab0 <Scr_GetEntityField(int, int)+0x424>
  a73a7c: b9403fe0     	ldr	w0, [sp, #0x3c]
  a73a80: b9401001     	ldr	w1, [x0, #0x10]
  a73a84: b9403fe0     	ldr	w0, [sp, #0x3c]
  a73a88: b9400800     	ldr	w0, [x0, #0x8]
  a73a8c: 52800003     	mov	w3, #0x0                // =0
  a73a90: 2a0003e2     	mov	w2, w0
  a73a94: b94037e0     	ldr	w0, [sp, #0x34]
  a73a98: 97dccc63     	bl	0x1a6c24 <void GScr_GetGenericField<unsigned char*, int, int, int>(unsigned char*, int, int, int)>
  a73a9c: 14000012     	b	0xa73ae4 <Scr_GetEntityField(int, int)+0x458>
  a73aa0: d503201f     	nop
  a73aa4: 14000004     	b	0xa73ab4 <Scr_GetEntityField(int, int)+0x428>
  a73aa8: d503201f     	nop
  a73aac: 14000002     	b	0xa73ab4 <Scr_GetEntityField(int, int)+0x428>
  a73ab0: d503201f     	nop
  a73ab4: b9403be2     	ldr	w2, [sp, #0x38]
  a73ab8: b9403fe1     	ldr	w1, [sp, #0x3c]
  a73abc: b94037e0     	ldr	w0, [sp, #0x34]
  a73ac0: d63f0040     	blr	x2
  a73ac4: 14000008     	b	0xa73ae4 <Scr_GetEntityField(int, int)+0x458>
  a73ac8: d503201f     	nop
  a73acc: 14000006     	b	0xa73ae4 <Scr_GetEntityField(int, int)+0x458>
  a73ad0: d503201f     	nop
  a73ad4: 14000004     	b	0xa73ae4 <Scr_GetEntityField(int, int)+0x458>
  a73ad8: d503201f     	nop
  a73adc: 14000002     	b	0xa73ae4 <Scr_GetEntityField(int, int)+0x458>
  a73ae0: d503201f     	nop
  a73ae4: a8c47bfd     	ldp	x29, x30, [sp], #0x40
  a73ae8: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

00a73cd0 <Scr_GetObjectField(unsigned int, int, int)>:
  a73cd0: a9be7bfd     	stp	x29, x30, [sp, #-0x20]!
  a73cd4: 910003fd     	mov	x29, sp
  a73cd8: b9001fe0     	str	w0, [sp, #0x1c]
  a73cdc: b9001be1     	str	w1, [sp, #0x18]
  a73ce0: b90017e2     	str	w2, [sp, #0x14]
  a73ce4: b9401fe0     	ldr	w0, [sp, #0x1c]
  a73ce8: 71000c1f     	cmp	w0, #0x3
  a73cec: 54000320     	b.eq	0xa73d50 <Scr_GetObjectField(unsigned int, int, int)+0x80>
  a73cf0: b9401fe0     	ldr	w0, [sp, #0x1c]
  a73cf4: 71000c1f     	cmp	w0, #0x3
  a73cf8: 54001128     	b.hi	0xa73f1c <Scr_GetObjectField(unsigned int, int, int)+0x24c>
  a73cfc: b9401fe0     	ldr	w0, [sp, #0x1c]
  a73d00: 7100081f     	cmp	w0, #0x2
  a73d04: 540006e0     	b.eq	0xa73de0 <Scr_GetObjectField(unsigned int, int, int)+0x110>
  a73d08: b9401fe0     	ldr	w0, [sp, #0x1c]
  a73d0c: 7100081f     	cmp	w0, #0x2
  a73d10: 54001068     	b.hi	0xa73f1c <Scr_GetObjectField(unsigned int, int, int)+0x24c>
  a73d14: b9401fe0     	ldr	w0, [sp, #0x1c]
  a73d18: 7100001f     	cmp	w0, #0x0
  a73d1c: 540000a0     	b.eq	0xa73d30 <Scr_GetObjectField(unsigned int, int, int)+0x60>
  a73d20: b9401fe0     	ldr	w0, [sp, #0x1c]
  a73d24: 7100041f     	cmp	w0, #0x1
  a73d28: 540000c0     	b.eq	0xa73d40 <Scr_GetObjectField(unsigned int, int, int)+0x70>
  a73d2c: 1400007c     	b	0xa73f1c <Scr_GetObjectField(unsigned int, int, int)+0x24c>
  a73d30: b94017e1     	ldr	w1, [sp, #0x14]
  a73d34: b9401be0     	ldr	w0, [sp, #0x18]
  a73d38: 97fffe55     	bl	0xa7368c <Scr_GetEntityField(int, int)>
  a73d3c: 14000079     	b	0xa73f20 <Scr_GetObjectField(unsigned int, int, int)+0x250>
  a73d40: b94017e1     	ldr	w1, [sp, #0x14]
  a73d44: b9401be0     	ldr	w0, [sp, #0x18]
  a73d48: 97fee170     	bl	0xa2c308 <Scr_GetHudElemField(int, int)>
  a73d4c: 14000075     	b	0xa73f20 <Scr_GetObjectField(unsigned int, int, int)+0x250>
  a73d50: b9401be1     	ldr	w1, [sp, #0x18]
  a73d54: 2a0103e0     	mov	w0, w1
  a73d58: 531e7400     	lsl	w0, w0, #2
  a73d5c: 0b010000     	add	w0, w0, w1
  a73d60: 531c6c00     	lsl	w0, w0, #4
  a73d64: 2a0003e1     	mov	w1, w0
  a73d68: d0007460     	adrp	x0, 0x1901000 <_GLOBAL_OFFSET_TABLE_+0x4a98>
  a73d6c: b944c800     	ldr	w0, [x0, #0x4c8]
  a73d70: 0b000020     	add	w0, w1, w0
  a73d74: 2a0003e5     	mov	w5, w0
  a73d78: f0007442     	adrp	x2, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  a73d7c: b944d442     	ldr	w2, [x2, #0x4d4]
  a73d80: b94017e1     	ldr	w1, [sp, #0x14]
  a73d84: 2a0103e0     	mov	w0, w1
  a73d88: 531f7800     	lsl	w0, w0, #1
  a73d8c: 0b010000     	add	w0, w0, w1
  a73d90: 531d7000     	lsl	w0, w0, #3
  a73d94: 11004000     	add	w0, w0, #0x10
  a73d98: 93407c00     	sxtw	x0, w0
  a73d9c: b8606844     	ldr	w4, [x2, x0]
  a73da0: f0007442     	adrp	x2, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  a73da4: b944d442     	ldr	w2, [x2, #0x4d4]
  a73da8: b94017e1     	ldr	w1, [sp, #0x14]
  a73dac: 2a0103e0     	mov	w0, w1
  a73db0: 531f7800     	lsl	w0, w0, #1
  a73db4: 0b010000     	add	w0, w0, w1
  a73db8: 531d7000     	lsl	w0, w0, #3
  a73dbc: 93407c00     	sxtw	x0, w0
  a73dc0: 8b000040     	add	x0, x2, x0
  a73dc4: b9400800     	ldr	w0, [x0, #0x8]
  a73dc8: 52800003     	mov	w3, #0x0                // =0
  a73dcc: 2a0003e2     	mov	w2, w0
  a73dd0: 2a0403e1     	mov	w1, w4
  a73dd4: 2a0503e0     	mov	w0, w5
  a73dd8: 97dccb93     	bl	0x1a6c24 <void GScr_GetGenericField<unsigned char*, int, int, int>(unsigned char*, int, int, int)>
  a73ddc: 14000050     	b	0xa73f1c <Scr_GetObjectField(unsigned int, int, int)+0x24c>
  a73de0: d503201f     	nop
  a73de4: f0007461     	adrp	x1, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  a73de8: b945b821     	ldr	w1, [x1, #0x5b8]
  a73dec: b94017e2     	ldr	w2, [sp, #0x14]
  a73df0: 52800380     	mov	w0, #0x1c               // =28
  a73df4: 1b007c40     	mul	w0, w2, w0
  a73df8: 11004000     	add	w0, w0, #0x10
  a73dfc: 93407c00     	sxtw	x0, w0
  a73e00: 8b000020     	add	x0, x1, x0
  a73e04: b9400800     	ldr	w0, [x0, #0x8]
  a73e08: f100001f     	cmp	x0, #0x0
  a73e0c: 54000581     	b.ne	0xa73ebc <Scr_GetObjectField(unsigned int, int, int)+0x1ec>
  a73e10: 90007460     	adrp	x0, 0x18ff000 <_GLOBAL_OFFSET_TABLE_+0x2a98>
  a73e14: b943cc00     	ldr	w0, [x0, #0x3cc]
  a73e18: b9400c02     	ldr	w2, [x0, #0xc]
  a73e1c: b9401be1     	ldr	w1, [sp, #0x18]
  a73e20: 2a0103e0     	mov	w0, w1
  a73e24: 531d7000     	lsl	w0, w0, #3
  a73e28: 0b010000     	add	w0, w0, w1
  a73e2c: 531c6c00     	lsl	w0, w0, #4
  a73e30: 2a0003e1     	mov	w1, w0
  a73e34: 2a0203e0     	mov	w0, w2
  a73e38: 0b000020     	add	w0, w1, w0
  a73e3c: 2a0003e6     	mov	w6, w0
  a73e40: f0007461     	adrp	x1, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  a73e44: b945b821     	ldr	w1, [x1, #0x5b8]
  a73e48: b94017e2     	ldr	w2, [sp, #0x14]
  a73e4c: 52800380     	mov	w0, #0x1c               // =28
  a73e50: 1b007c40     	mul	w0, w2, w0
  a73e54: 11004000     	add	w0, w0, #0x10
  a73e58: 93407c00     	sxtw	x0, w0
  a73e5c: b8606824     	ldr	w4, [x1, x0]
  a73e60: f0007461     	adrp	x1, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  a73e64: b945b821     	ldr	w1, [x1, #0x5b8]
  a73e68: b94017e2     	ldr	w2, [sp, #0x14]
  a73e6c: 52800380     	mov	w0, #0x1c               // =28
  a73e70: 1b007c40     	mul	w0, w2, w0
  a73e74: 93407c00     	sxtw	x0, w0
  a73e78: 8b000020     	add	x0, x1, x0
  a73e7c: b9400805     	ldr	w5, [x0, #0x8]
  a73e80: f0007461     	adrp	x1, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  a73e84: b945b821     	ldr	w1, [x1, #0x5b8]
  a73e88: b94017e2     	ldr	w2, [sp, #0x14]
  a73e8c: 52800380     	mov	w0, #0x1c               // =28
  a73e90: 1b007c40     	mul	w0, w2, w0
  a73e94: 11004000     	add	w0, w0, #0x10
  a73e98: 93407c00     	sxtw	x0, w0
  a73e9c: 8b000020     	add	x0, x1, x0
  a73ea0: b9400400     	ldr	w0, [x0, #0x4]
  a73ea4: 2a0003e3     	mov	w3, w0
  a73ea8: 2a0503e2     	mov	w2, w5
  a73eac: 2a0403e1     	mov	w1, w4
  a73eb0: 2a0603e0     	mov	w0, w6
  a73eb4: 97fff8af     	bl	0xa72170 <GScr_GetGenericField(unsigned char*, int, int, unsigned int)>
  a73eb8: 1400001a     	b	0xa73f20 <Scr_GetObjectField(unsigned int, int, int)+0x250>
  a73ebc: f0007461     	adrp	x1, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  a73ec0: b945b821     	ldr	w1, [x1, #0x5b8]
  a73ec4: b94017e2     	ldr	w2, [sp, #0x14]
  a73ec8: 52800380     	mov	w0, #0x1c               // =28
  a73ecc: 1b007c40     	mul	w0, w2, w0
  a73ed0: 11004000     	add	w0, w0, #0x10
  a73ed4: 93407c00     	sxtw	x0, w0
  a73ed8: 8b000020     	add	x0, x1, x0
  a73edc: b9400802     	ldr	w2, [x0, #0x8]
  a73ee0: 90007460     	adrp	x0, 0x18ff000 <_GLOBAL_OFFSET_TABLE_+0x2a98>
  a73ee4: b943cc00     	ldr	w0, [x0, #0x3cc]
  a73ee8: b9400c03     	ldr	w3, [x0, #0xc]
  a73eec: b9401be1     	ldr	w1, [sp, #0x18]
  a73ef0: 2a0103e0     	mov	w0, w1
  a73ef4: 531d7000     	lsl	w0, w0, #3
  a73ef8: 0b010000     	add	w0, w0, w1
  a73efc: 531c6c00     	lsl	w0, w0, #4
  a73f00: 2a0003e1     	mov	w1, w0
  a73f04: 2a0303e0     	mov	w0, w3
  a73f08: 0b000020     	add	w0, w1, w0
  a73f0c: 2a0003e0     	mov	w0, w0
  a73f10: b94017e1     	ldr	w1, [sp, #0x14]
  a73f14: d63f0040     	blr	x2
  a73f18: 14000002     	b	0xa73f20 <Scr_GetObjectField(unsigned int, int, int)+0x250>
  a73f1c: d503201f     	nop
  a73f20: a8c27bfd     	ldp	x29, x30, [sp], #0x20
  a73f24: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

00a73f28 <Scr_SetObjectField(unsigned int, int, int)>:
  a73f28: a9bd7bfd     	stp	x29, x30, [sp, #-0x30]!
  a73f2c: 910003fd     	mov	x29, sp
  a73f30: b9001fe0     	str	w0, [sp, #0x1c]
  a73f34: b9001be1     	str	w1, [sp, #0x18]
  a73f38: b90017e2     	str	w2, [sp, #0x14]
  a73f3c: b9401fe0     	ldr	w0, [sp, #0x1c]
  a73f40: 71000c1f     	cmp	w0, #0x3
  a73f44: 54000e20     	b.eq	0xa74108 <Scr_SetObjectField(unsigned int, int, int)+0x1e0>
  a73f48: b9401fe0     	ldr	w0, [sp, #0x1c]
  a73f4c: 71000c1f     	cmp	w0, #0x3
  a73f50: 54000f88     	b.hi	0xa74140 <Scr_SetObjectField(unsigned int, int, int)+0x218>
  a73f54: b9401fe0     	ldr	w0, [sp, #0x1c]
  a73f58: 7100081f     	cmp	w0, #0x2
  a73f5c: 54000b80     	b.eq	0xa740cc <Scr_SetObjectField(unsigned int, int, int)+0x1a4>
  a73f60: b9401fe0     	ldr	w0, [sp, #0x1c]
  a73f64: 7100081f     	cmp	w0, #0x2
  a73f68: 54000ec8     	b.hi	0xa74140 <Scr_SetObjectField(unsigned int, int, int)+0x218>
  a73f6c: b9401fe0     	ldr	w0, [sp, #0x1c]
  a73f70: 7100001f     	cmp	w0, #0x0
  a73f74: 540000a0     	b.eq	0xa73f88 <Scr_SetObjectField(unsigned int, int, int)+0x60>
  a73f78: b9401fe0     	ldr	w0, [sp, #0x1c]
  a73f7c: 7100041f     	cmp	w0, #0x1
  a73f80: 54000100     	b.eq	0xa73fa0 <Scr_SetObjectField(unsigned int, int, int)+0x78>
  a73f84: 1400006f     	b	0xa74140 <Scr_SetObjectField(unsigned int, int, int)+0x218>
  a73f88: b94017e1     	ldr	w1, [sp, #0x14]
  a73f8c: b9401be0     	ldr	w0, [sp, #0x18]
  a73f90: 97e99b93     	bl	0x4daddc <Scr_SetEntityField(int, int)>
  a73f94: b9002be0     	str	w0, [sp, #0x28]
  a73f98: b9402be0     	ldr	w0, [sp, #0x28]
  a73f9c: 1400006b     	b	0xa74148 <Scr_SetObjectField(unsigned int, int, int)+0x220>
  a73fa0: d0007462     	adrp	x2, 0x1901000 <_GLOBAL_OFFSET_TABLE_+0x4a98>
  a73fa4: b943bc42     	ldr	w2, [x2, #0x3bc]
  a73fa8: b94017e1     	ldr	w1, [sp, #0x14]
  a73fac: 2a0103e0     	mov	w0, w1
  a73fb0: 531d7000     	lsl	w0, w0, #3
  a73fb4: 0b010000     	add	w0, w0, w1
  a73fb8: 531e7400     	lsl	w0, w0, #2
  a73fbc: 11004000     	add	w0, w0, #0x10
  a73fc0: 93407c00     	sxtw	x0, w0
  a73fc4: 8b000040     	add	x0, x2, x0
  a73fc8: b9400c00     	ldr	w0, [x0, #0xc]
  a73fcc: f100001f     	cmp	x0, #0x0
  a73fd0: 540004c1     	b.ne	0xa74068 <Scr_SetObjectField(unsigned int, int, int)+0x140>
  a73fd4: b9401be1     	ldr	w1, [sp, #0x18]
  a73fd8: 2a0103e0     	mov	w0, w1
  a73fdc: 531c6c00     	lsl	w0, w0, #4
  a73fe0: 0b010000     	add	w0, w0, w1
  a73fe4: 531d7000     	lsl	w0, w0, #3
  a73fe8: 2a0003e1     	mov	w1, w0
  a73fec: d0007480     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a73ff0: b94e5400     	ldr	w0, [x0, #0xe54]
  a73ff4: 0b000020     	add	w0, w1, w0
  a73ff8: 2a0003e5     	mov	w5, w0
  a73ffc: d0007462     	adrp	x2, 0x1901000 <_GLOBAL_OFFSET_TABLE_+0x4a98>
  a74000: b943bc42     	ldr	w2, [x2, #0x3bc]
  a74004: b94017e1     	ldr	w1, [sp, #0x14]
  a74008: 2a0103e0     	mov	w0, w1
  a7400c: 531d7000     	lsl	w0, w0, #3
  a74010: 0b010000     	add	w0, w0, w1
  a74014: 531e7400     	lsl	w0, w0, #2
  a74018: 11004000     	add	w0, w0, #0x10
  a7401c: 93407c00     	sxtw	x0, w0
  a74020: b8606844     	ldr	w4, [x2, x0]
  a74024: b0007462     	adrp	x2, 0x1901000 <_GLOBAL_OFFSET_TABLE_+0x4a98>
  a74028: b943bc42     	ldr	w2, [x2, #0x3bc]
  a7402c: b94017e1     	ldr	w1, [sp, #0x14]
  a74030: 2a0103e0     	mov	w0, w1
  a74034: 531d7000     	lsl	w0, w0, #3
  a74038: 0b010000     	add	w0, w0, w1
  a7403c: 531e7400     	lsl	w0, w0, #2
  a74040: 93407c00     	sxtw	x0, w0
  a74044: 8b000040     	add	x0, x2, x0
  a74048: b9400800     	ldr	w0, [x0, #0x8]
  a7404c: 52800003     	mov	w3, #0x0                // =0
  a74050: 2a0003e2     	mov	w2, w0
  a74054: 2a0403e1     	mov	w1, w4
  a74058: 2a0503e0     	mov	w0, w5
  a7405c: 97fff915     	bl	0xa724b0 <GScr_SetGenericField(unsigned char*, int, int, unsigned int)>
  a74060: 52800020     	mov	w0, #0x1                // =1
  a74064: 14000039     	b	0xa74148 <Scr_SetObjectField(unsigned int, int, int)+0x220>
  a74068: b0007462     	adrp	x2, 0x1901000 <_GLOBAL_OFFSET_TABLE_+0x4a98>
  a7406c: b943bc42     	ldr	w2, [x2, #0x3bc]
  a74070: b94017e1     	ldr	w1, [sp, #0x14]
  a74074: 2a0103e0     	mov	w0, w1
  a74078: 531d7000     	lsl	w0, w0, #3
  a7407c: 0b010000     	add	w0, w0, w1
  a74080: 531e7400     	lsl	w0, w0, #2
  a74084: 11004000     	add	w0, w0, #0x10
  a74088: 93407c00     	sxtw	x0, w0
  a7408c: 8b000040     	add	x0, x2, x0
  a74090: b9400c02     	ldr	w2, [x0, #0xc]
  a74094: b9401be1     	ldr	w1, [sp, #0x18]
  a74098: 2a0103e0     	mov	w0, w1
  a7409c: 531c6c00     	lsl	w0, w0, #4
  a740a0: 0b010000     	add	w0, w0, w1
  a740a4: 531d7000     	lsl	w0, w0, #3
  a740a8: 2a0003e1     	mov	w1, w0
  a740ac: b0007480     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a740b0: b94e5400     	ldr	w0, [x0, #0xe54]
  a740b4: 0b000020     	add	w0, w1, w0
  a740b8: 2a0003e0     	mov	w0, w0
  a740bc: b94017e1     	ldr	w1, [sp, #0x14]
  a740c0: d63f0040     	blr	x2
  a740c4: 52800020     	mov	w0, #0x1                // =1
  a740c8: 14000020     	b	0xa74148 <Scr_SetObjectField(unsigned int, int, int)+0x220>
  a740cc: b0007462     	adrp	x2, 0x1901000 <_GLOBAL_OFFSET_TABLE_+0x4a98>
  a740d0: b943bc42     	ldr	w2, [x2, #0x3bc]
  a740d4: b94017e1     	ldr	w1, [sp, #0x14]
  a740d8: 2a0103e0     	mov	w0, w1
  a740dc: 531d7000     	lsl	w0, w0, #3
  a740e0: 0b010000     	add	w0, w0, w1
  a740e4: 531e7400     	lsl	w0, w0, #2
  a740e8: 93407c00     	sxtw	x0, w0
  a740ec: b8606840     	ldr	w0, [x2, x0]
  a740f0: 2a0003e1     	mov	w1, w0
  a740f4: f0003be0     	adrp	x0, 0x11f3000 <NAN+0x618>
  a740f8: 112c8000     	add	w0, w0, #0xb20
  a740fc: 9411c73b     	bl	0xee5de8 <va(char*, ...)>
  a74100: b9002fe0     	str	w0, [sp, #0x2c]
  a74104: 14000006     	b	0xa7411c <Scr_SetObjectField(unsigned int, int, int)+0x1f4>
  a74108: f0003be0     	adrp	x0, 0x11f3000 <NAN+0x618>
  a7410c: 112d2000     	add	w0, w0, #0xb48
  a74110: 9411c736     	bl	0xee5de8 <va(char*, ...)>
  a74114: b9002fe0     	str	w0, [sp, #0x2c]
  a74118: d503201f     	nop
  a7411c: b9402fe1     	ldr	w1, [sp, #0x2c]
  a74120: 52800000     	mov	w0, #0x0                // =0
  a74124: 97e99c28     	bl	0x4db1c4 <Scr_SetErrorMessage(int, char*)>
  a74128: b0007480     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a7412c: b94c0c00     	ldr	w0, [x0, #0xc0c]
  a74130: 3900581f     	strb	wzr, [x0, #0x16]
  a74134: 52800000     	mov	w0, #0x0                // =0
  a74138: 97e967ae     	bl	0x4cdff0 <Scr_ErrorInternal(int)>
  a7413c: 14000002     	b	0xa74144 <Scr_SetObjectField(unsigned int, int, int)+0x21c>
  a74140: d503201f     	nop
  a74144: 52800020     	mov	w0, #0x1                // =1
  a74148: a8c37bfd     	ldp	x29, x30, [sp], #0x30
  a7414c: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

002e37d4 <BG_GetAmmoNotInClip(playerState_s*, Weapon)>:
  2e37d4: a9bd7bfd     	stp	x29, x30, [sp, #-0x30]!
  2e37d8: 910003fd     	mov	x29, sp
  2e37dc: b9001fe0     	str	w0, [sp, #0x1c]
  2e37e0: b9001be1     	str	w1, [sp, #0x18]
  2e37e4: b9401be0     	ldr	w0, [sp, #0x18]
  2e37e8: 940003a7     	bl	0x2e4684 <BG_GetWeaponForAmmoPool(Weapon)>
  2e37ec: b90023e0     	str	w0, [sp, #0x20]
  2e37f0: b9002fff     	str	wzr, [sp, #0x2c]
  2e37f4: b9401fe0     	ldr	w0, [sp, #0x1c]
  2e37f8: 11092000     	add	w0, w0, #0x248
  2e37fc: b9002be0     	str	w0, [sp, #0x28]
  2e3800: b9402be0     	ldr	w0, [sp, #0x28]
  2e3804: b9400001     	ldr	w1, [x0]
  2e3808: b94023e0     	ldr	w0, [sp, #0x20]
  2e380c: 6b00003f     	cmp	w1, w0
  2e3810: 54000121     	b.ne	0x2e3834 <BG_GetAmmoNotInClip(playerState_s*, Weapon)+0x60>
  2e3814: b9401fe1     	ldr	w1, [sp, #0x1c]
  2e3818: b9402fe0     	ldr	w0, [sp, #0x2c]
  2e381c: 1103e000     	add	w0, w0, #0xf8
  2e3820: 531e7400     	lsl	w0, w0, #2
  2e3824: 93407c00     	sxtw	x0, w0
  2e3828: 8b000020     	add	x0, x1, x0
  2e382c: b9400c00     	ldr	w0, [x0, #0xc]
  2e3830: 1400000b     	b	0x2e385c <BG_GetAmmoNotInClip(playerState_s*, Weapon)+0x88>
  2e3834: b9402fe0     	ldr	w0, [sp, #0x2c]
  2e3838: 11000400     	add	w0, w0, #0x1
  2e383c: b9002fe0     	str	w0, [sp, #0x2c]
  2e3840: b9402be0     	ldr	w0, [sp, #0x28]
  2e3844: 11007000     	add	w0, w0, #0x1c
  2e3848: b9002be0     	str	w0, [sp, #0x28]
  2e384c: b9402fe0     	ldr	w0, [sp, #0x2c]
  2e3850: 7100381f     	cmp	w0, #0xe
  2e3854: 54fffd6d     	b.le	0x2e3800 <BG_GetAmmoNotInClip(playerState_s*, Weapon)+0x2c>
  2e3858: 52800000     	mov	w0, #0x0                // =0
  2e385c: a8c37bfd     	ldp	x29, x30, [sp], #0x30
  2e3860: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

009ab578 <Dvar_WriteVariables(int)>:
  9ab578: a9bc7bfd     	stp	x29, x30, [sp, #-0x40]!
  9ab57c: 910003fd     	mov	x29, sp
  9ab580: f9000bf3     	str	x19, [sp, #0x10]
  9ab584: b9002fe0     	str	w0, [sp, #0x2c]
  9ab588: 97fff451     	bl	0x9a86cc <Dvar_Sort()>
  9ab58c: b9003fff     	str	wzr, [sp, #0x3c]
  9ab590: 14000037     	b	0x9ab66c <Dvar_WriteVariables(int)+0xf4>
  9ab594: f0007a81     	adrp	x1, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  9ab598: b9490c21     	ldr	w1, [x1, #0x90c]
  9ab59c: b9403fe0     	ldr	w0, [sp, #0x3c]
  9ab5a0: 531e7400     	lsl	w0, w0, #2
  9ab5a4: 93407c00     	sxtw	x0, w0
  9ab5a8: b8606820     	ldr	w0, [x1, x0]
  9ab5ac: b90033e0     	str	w0, [sp, #0x30]
  9ab5b0: b00041a0     	adrp	x0, 0x11e0000 <NAN+0x30>
  9ab5b4: 11038000     	add	w0, w0, #0xe0
  9ab5b8: b9003be0     	str	w0, [sp, #0x38]
  9ab5bc: b94033e0     	ldr	w0, [sp, #0x30]
  9ab5c0: 7100001f     	cmp	w0, #0x0
  9ab5c4: 54000080     	b.eq	0x9ab5d4 <Dvar_WriteVariables(int)+0x5c>
  9ab5c8: b94033e0     	ldr	w0, [sp, #0x30]
  9ab5cc: b9400000     	ldr	w0, [x0]
  9ab5d0: b9003be0     	str	w0, [sp, #0x38]
  9ab5d4: b00041a0     	adrp	x0, 0x11e0000 <NAN+0x30>
  9ab5d8: 11156001     	add	w1, w0, #0x558
  9ab5dc: b9403be0     	ldr	w0, [sp, #0x38]
  9ab5e0: 9414da57     	bl	0xee1f3c <I_stricmp(char*, char*)>
  9ab5e4: 7100001f     	cmp	w0, #0x0
  9ab5e8: 1a9f07e0     	cset	w0, ne
  9ab5ec: 12001c00     	and	w0, w0, #0xff
  9ab5f0: 12000000     	and	w0, w0, #0x1
  9ab5f4: 7100001f     	cmp	w0, #0x0
  9ab5f8: 54000340     	b.eq	0x9ab660 <Dvar_WriteVariables(int)+0xe8>
  9ab5fc: b94033e0     	ldr	w0, [sp, #0x30]
  9ab600: 7100001f     	cmp	w0, #0x0
  9ab604: 54000061     	b.ne	0x9ab610 <Dvar_WriteVariables(int)+0x98>
  9ab608: b90037ff     	str	wzr, [sp, #0x34]
  9ab60c: 14000004     	b	0x9ab61c <Dvar_WriteVariables(int)+0xa4>
  9ab610: b94033e0     	ldr	w0, [sp, #0x30]
  9ab614: b9400c00     	ldr	w0, [x0, #0xc]
  9ab618: b90037e0     	str	w0, [sp, #0x34]
  9ab61c: b94037e0     	ldr	w0, [sp, #0x34]
  9ab620: 12000000     	and	w0, w0, #0x1
  9ab624: 7100001f     	cmp	w0, #0x0
  9ab628: 540001c0     	b.eq	0x9ab660 <Dvar_WriteVariables(int)+0xe8>
  9ab62c: b94033e0     	ldr	w0, [sp, #0x30]
  9ab630: b9400013     	ldr	w19, [x0]
  9ab634: b94033e0     	ldr	w0, [sp, #0x30]
  9ab638: a9428801     	ldp	x1, x2, [x0, #0x28]
  9ab63c: b94033e0     	ldr	w0, [sp, #0x30]
  9ab640: 97f51aef     	bl	0x6f21fc <Dvar_ValueToString(dvar_t*, DvarValue)>
  9ab644: 2a0003e0     	mov	w0, w0
  9ab648: 2a0003e3     	mov	w3, w0
  9ab64c: 2a1303e2     	mov	w2, w19
  9ab650: b00041a0     	adrp	x0, 0x11e0000 <NAN+0x30>
  9ab654: 1115e001     	add	w1, w0, #0x578
  9ab658: b9402fe0     	ldr	w0, [sp, #0x2c]
  9ab65c: 97fcd6a0     	bl	0x8e10dc <FS_Printf(int, char*, ...)>
  9ab660: b9403fe0     	ldr	w0, [sp, #0x3c]
  9ab664: 11000400     	add	w0, w0, #0x1
  9ab668: b9003fe0     	str	w0, [sp, #0x3c]
  9ab66c: 90007ac0     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  9ab670: b94da000     	ldr	w0, [x0, #0xda0]
  9ab674: b9400000     	ldr	w0, [x0]
  9ab678: b9403fe1     	ldr	w1, [sp, #0x3c]
  9ab67c: 6b00003f     	cmp	w1, w0
  9ab680: 54fff8ab     	b.lt	0x9ab594 <Dvar_WriteVariables(int)+0x1c>
  9ab684: d503201f     	nop
  9ab688: f9400bf3     	ldr	x19, [sp, #0x10]
  9ab68c: a8c47bfd     	ldp	x29, x30, [sp], #0x40
  9ab690: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

003941cc <Recorder_GotoTime_f()>:
  3941cc: d503201f     	nop
  3941d0: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

00a6d968 <ScriptEnt_GetMethod(char**, int*, int*)>:
  a6d968: d100c3ff     	sub	sp, sp, #0x30
  a6d96c: b9000fe0     	str	w0, [sp, #0xc]
  a6d970: b9000be1     	str	w1, [sp, #0x8]
  a6d974: b90007e2     	str	w2, [sp, #0x4]
  a6d978: b9001fff     	str	wzr, [sp, #0x1c]
  a6d97c: b90023ff     	str	wzr, [sp, #0x20]
  a6d980: b00074a1     	adrp	x1, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  a6d984: b9416821     	ldr	w1, [x1, #0x168]
  a6d988: b94023e0     	ldr	w0, [sp, #0x20]
  a6d98c: 0b000020     	add	w0, w1, w0
  a6d990: 2a0003e0     	mov	w0, w0
  a6d994: b9400000     	ldr	w0, [x0]
  a6d998: b90027e0     	str	w0, [sp, #0x24]
  a6d99c: b9400fe0     	ldr	w0, [sp, #0xc]
  a6d9a0: b9400000     	ldr	w0, [x0]
  a6d9a4: b9002fe0     	str	w0, [sp, #0x2c]
  a6d9a8: b9402fe0     	ldr	w0, [sp, #0x2c]
  a6d9ac: 39400000     	ldrb	w0, [x0]
  a6d9b0: 39006be0     	strb	w0, [sp, #0x1a]
  a6d9b4: b94027e0     	ldr	w0, [sp, #0x24]
  a6d9b8: 39400000     	ldrb	w0, [x0]
  a6d9bc: 39406be1     	ldrb	w1, [sp, #0x1a]
  a6d9c0: 6b00003f     	cmp	w1, w0
  a6d9c4: 1a9f27e0     	cset	w0, lo
  a6d9c8: 39006fe0     	strb	w0, [sp, #0x1b]
  a6d9cc: b94027e0     	ldr	w0, [sp, #0x24]
  a6d9d0: 39400000     	ldrb	w0, [x0]
  a6d9d4: 39406be1     	ldrb	w1, [sp, #0x1a]
  a6d9d8: 6b00003f     	cmp	w1, w0
  a6d9dc: 54000160     	b.eq	0xa6da08 <ScriptEnt_GetMethod(char**, int*, int*)+0xa0>
  a6d9e0: d503201f     	nop
  a6d9e4: 14000002     	b	0xa6d9ec <ScriptEnt_GetMethod(char**, int*, int*)+0x84>
  a6d9e8: d503201f     	nop
  a6d9ec: 39406fe1     	ldrb	w1, [sp, #0x1b]
  a6d9f0: 39406fe0     	ldrb	w0, [sp, #0x1b]
  a6d9f4: 0b000020     	add	w0, w1, w0
  a6d9f8: 52800021     	mov	w1, #0x1                // =1
  a6d9fc: 4b000020     	sub	w0, w1, w0
  a6da00: b9002be0     	str	w0, [sp, #0x28]
  a6da04: 14000022     	b	0xa6da8c <ScriptEnt_GetMethod(char**, int*, int*)+0x124>
  a6da08: 39406be0     	ldrb	w0, [sp, #0x1a]
  a6da0c: 7100001f     	cmp	w0, #0x0
  a6da10: 540003a0     	b.eq	0xa6da84 <ScriptEnt_GetMethod(char**, int*, int*)+0x11c>
  a6da14: b9402fe0     	ldr	w0, [sp, #0x2c]
  a6da18: 39400400     	ldrb	w0, [x0, #0x1]
  a6da1c: 39006be0     	strb	w0, [sp, #0x1a]
  a6da20: b94027e0     	ldr	w0, [sp, #0x24]
  a6da24: 11000400     	add	w0, w0, #0x1
  a6da28: 2a0003e0     	mov	w0, w0
  a6da2c: 39400000     	ldrb	w0, [x0]
  a6da30: 39406be1     	ldrb	w1, [sp, #0x1a]
  a6da34: 6b00003f     	cmp	w1, w0
  a6da38: 1a9f27e0     	cset	w0, lo
  a6da3c: 39006fe0     	strb	w0, [sp, #0x1b]
  a6da40: b94027e0     	ldr	w0, [sp, #0x24]
  a6da44: 11000400     	add	w0, w0, #0x1
  a6da48: 2a0003e0     	mov	w0, w0
  a6da4c: 39400000     	ldrb	w0, [x0]
  a6da50: 39406be1     	ldrb	w1, [sp, #0x1a]
  a6da54: 6b00003f     	cmp	w1, w0
  a6da58: 54fffc81     	b.ne	0xa6d9e8 <ScriptEnt_GetMethod(char**, int*, int*)+0x80>
  a6da5c: b9402fe0     	ldr	w0, [sp, #0x2c]
  a6da60: 11000800     	add	w0, w0, #0x2
  a6da64: b9002fe0     	str	w0, [sp, #0x2c]
  a6da68: b94027e0     	ldr	w0, [sp, #0x24]
  a6da6c: 11000800     	add	w0, w0, #0x2
  a6da70: b90027e0     	str	w0, [sp, #0x24]
  a6da74: 39406be0     	ldrb	w0, [sp, #0x1a]
  a6da78: 7100001f     	cmp	w0, #0x0
  a6da7c: 54fff961     	b.ne	0xa6d9a8 <ScriptEnt_GetMethod(char**, int*, int*)+0x40>
  a6da80: 14000002     	b	0xa6da88 <ScriptEnt_GetMethod(char**, int*, int*)+0x120>
  a6da84: d503201f     	nop
  a6da88: b9002bff     	str	wzr, [sp, #0x28]
  a6da8c: b9402be0     	ldr	w0, [sp, #0x28]
  a6da90: 7100001f     	cmp	w0, #0x0
  a6da94: 54000661     	b.ne	0xa6db60 <ScriptEnt_GetMethod(char**, int*, int*)+0x1f8>
  a6da98: b00074a2     	adrp	x2, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  a6da9c: b9416842     	ldr	w2, [x2, #0x168]
  a6daa0: b9401fe1     	ldr	w1, [sp, #0x1c]
  a6daa4: 2a0103e0     	mov	w0, w1
  a6daa8: 531f7800     	lsl	w0, w0, #1
  a6daac: 0b010000     	add	w0, w0, w1
  a6dab0: 531d7000     	lsl	w0, w0, #3
  a6dab4: 93407c00     	sxtw	x0, w0
  a6dab8: 8b000040     	add	x0, x2, x0
  a6dabc: b9400800     	ldr	w0, [x0, #0x8]
  a6dac0: b9002be0     	str	w0, [sp, #0x28]
  a6dac4: b00074a2     	adrp	x2, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  a6dac8: b9416842     	ldr	w2, [x2, #0x168]
  a6dacc: b9401fe1     	ldr	w1, [sp, #0x1c]
  a6dad0: 2a0103e0     	mov	w0, w1
  a6dad4: 531f7800     	lsl	w0, w0, #1
  a6dad8: 0b010000     	add	w0, w0, w1
  a6dadc: 531d7000     	lsl	w0, w0, #3
  a6dae0: 93407c00     	sxtw	x0, w0
  a6dae4: b8606841     	ldr	w1, [x2, x0]
  a6dae8: b9400fe0     	ldr	w0, [sp, #0xc]
  a6daec: b9000001     	str	w1, [x0]
  a6daf0: b9400be0     	ldr	w0, [sp, #0x8]
  a6daf4: b9402be1     	ldr	w1, [sp, #0x28]
  a6daf8: b9000001     	str	w1, [x0]
  a6dafc: b00074a2     	adrp	x2, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  a6db00: b9416842     	ldr	w2, [x2, #0x168]
  a6db04: b9401fe1     	ldr	w1, [sp, #0x1c]
  a6db08: 2a0103e0     	mov	w0, w1
  a6db0c: 531f7800     	lsl	w0, w0, #1
  a6db10: 0b010000     	add	w0, w0, w1
  a6db14: 531d7000     	lsl	w0, w0, #3
  a6db18: 11004000     	add	w0, w0, #0x10
  a6db1c: 93407c00     	sxtw	x0, w0
  a6db20: b8606840     	ldr	w0, [x2, x0]
  a6db24: b90017e0     	str	w0, [sp, #0x14]
  a6db28: b00074a2     	adrp	x2, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  a6db2c: b9416842     	ldr	w2, [x2, #0x168]
  a6db30: b9401fe1     	ldr	w1, [sp, #0x1c]
  a6db34: 2a0103e0     	mov	w0, w1
  a6db38: 531f7800     	lsl	w0, w0, #1
  a6db3c: 0b010000     	add	w0, w0, w1
  a6db40: 531d7000     	lsl	w0, w0, #3
  a6db44: 93407c00     	sxtw	x0, w0
  a6db48: 8b000040     	add	x0, x2, x0
  a6db4c: b9400c01     	ldr	w1, [x0, #0xc]
  a6db50: b94007e0     	ldr	w0, [sp, #0x4]
  a6db54: b9000001     	str	w1, [x0]
  a6db58: b94017e0     	ldr	w0, [sp, #0x14]
  a6db5c: 1400000b     	b	0xa6db88 <ScriptEnt_GetMethod(char**, int*, int*)+0x220>
  a6db60: b94023e0     	ldr	w0, [sp, #0x20]
  a6db64: 11006000     	add	w0, w0, #0x18
  a6db68: b90023e0     	str	w0, [sp, #0x20]
  a6db6c: b9401fe0     	ldr	w0, [sp, #0x1c]
  a6db70: 11000400     	add	w0, w0, #0x1
  a6db74: b9001fe0     	str	w0, [sp, #0x1c]
  a6db78: b94023e0     	ldr	w0, [sp, #0x20]
  a6db7c: 71083c1f     	cmp	w0, #0x20f
  a6db80: 54fff009     	b.ls	0xa6d980 <ScriptEnt_GetMethod(char**, int*, int*)+0x18>
  a6db84: d2800000     	mov	x0, #0x0                // =0
  a6db88: 9100c3ff     	add	sp, sp, #0x30
  a6db8c: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

0030d34c <BG_GetHeldWeaponSlot(playerState_s*, Weapon)>:
  30d34c: d10083ff     	sub	sp, sp, #0x20
  30d350: b9000fe0     	str	w0, [sp, #0xc]
  30d354: b9000be1     	str	w1, [sp, #0x8]
  30d358: b9001fff     	str	wzr, [sp, #0x1c]
  30d35c: b9400fe0     	ldr	w0, [sp, #0xc]
  30d360: 11092000     	add	w0, w0, #0x248
  30d364: b9001be0     	str	w0, [sp, #0x18]
  30d368: b9400be1     	ldr	w1, [sp, #0x8]
  30d36c: b9401be0     	ldr	w0, [sp, #0x18]
  30d370: b9400000     	ldr	w0, [x0]
  30d374: 6b00003f     	cmp	w1, w0
  30d378: 54000061     	b.ne	0x30d384 <BG_GetHeldWeaponSlot(playerState_s*, Weapon)+0x38>
  30d37c: b9401fe0     	ldr	w0, [sp, #0x1c]
  30d380: 1400000b     	b	0x30d3ac <BG_GetHeldWeaponSlot(playerState_s*, Weapon)+0x60>
  30d384: b9401fe0     	ldr	w0, [sp, #0x1c]
  30d388: 11000400     	add	w0, w0, #0x1
  30d38c: b9001fe0     	str	w0, [sp, #0x1c]
  30d390: b9401be0     	ldr	w0, [sp, #0x18]
  30d394: 11007000     	add	w0, w0, #0x1c
  30d398: b9001be0     	str	w0, [sp, #0x18]
  30d39c: b9401fe0     	ldr	w0, [sp, #0x1c]
  30d3a0: 7100381f     	cmp	w0, #0xe
  30d3a4: 54fffe2d     	b.le	0x30d368 <BG_GetHeldWeaponSlot(playerState_s*, Weapon)+0x1c>
  30d3a8: 12800000     	mov	w0, #-0x1               // =-1
  30d3ac: 910083ff     	add	sp, sp, #0x20
  30d3b0: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

0078e2f0 <GScr_LoadLevelScript()>:
  78e2f0: a9b47bfd     	stp	x29, x30, [sp, #-0xc0]!
  78e2f4: 910003fd     	mov	x29, sp
  78e2f8: 9101a3e0     	add	x0, sp, #0x68
  78e2fc: 11001000     	add	w0, w0, #0x4
  78e300: 2a0003e0     	mov	w0, w0
  78e304: b940b7e1     	ldr	w1, [sp, #0xb4]
  78e308: b9000001     	str	w1, [x0]
  78e30c: 900051a0     	adrp	x0, 0x11c2000 <NAN+0x4c0>
  78e310: 11294000     	add	w0, w0, #0xa50
  78e314: b9006be0     	str	w0, [sp, #0x68]
  78e318: 9101a3e0     	add	x0, sp, #0x68
  78e31c: 11002000     	add	w0, w0, #0x8
  78e320: 2a0003e0     	mov	w0, w0
  78e324: f94057e1     	ldr	x1, [sp, #0xa8]
  78e328: b9000001     	str	w1, [x0]
  78e32c: f94057e0     	ldr	x0, [sp, #0xa8]
  78e330: d360fc01     	lsr	x1, x0, #32
  78e334: 9101a3e0     	add	x0, sp, #0x68
  78e338: 11003000     	add	w0, w0, #0xc
  78e33c: 2a0003e0     	mov	w0, w0
  78e340: b9000001     	str	w1, [x0]
  78e344: b9009bff     	str	wzr, [sp, #0x98]
  78e348: 910263e0     	add	x0, sp, #0x98
  78e34c: 97ecaca3     	bl	0x2b95d8 <ghidra_bytes<16> ZEXT816<int>(int const&)>
  78e350: a90887e0     	stp	x0, x1, [sp, #0x88]
  78e354: 910223e0     	add	x0, sp, #0x88
  78e358: 52800801     	mov	w1, #0x40               // =64
  78e35c: 97e964b8     	bl	0x1e763c <ghidra_bytes<16>::operator<<(int) const>
  78e360: a90787e0     	stp	x0, x1, [sp, #0x78]
  78e364: 9101e3e0     	add	x0, sp, #0x78
  78e368: 97e96503     	bl	0x1e7774 <ghidra_bytes<16>::operator DvarLimits<DvarLimits, void>() const>
  78e36c: aa0003e2     	mov	x2, x0
  78e370: aa0103e3     	mov	x3, x1
  78e374: 900051a0     	adrp	x0, 0x11c2000 <NAN+0x4c0>
  78e378: 11296007     	add	w7, w0, #0xa58
  78e37c: aa0203e5     	mov	x5, x2
  78e380: aa0303e6     	mov	x6, x3
  78e384: a94693e3     	ldp	x3, x4, [sp, #0x68]
  78e388: 52800882     	mov	w2, #0x44               // =68
  78e38c: 52800101     	mov	w1, #0x8                // =8
  78e390: 900051a0     	adrp	x0, 0x11c2000 <NAN+0x4c0>
  78e394: 1129c000     	add	w0, w0, #0xa70
  78e398: 97e83018     	bl	0x19a3f8 <dvar_t* Dvar_RegisterVariant<char const*, dvarType_t__enumerators, int, DvarValue, DvarLimits, char const*>(char const*, dvarType_t__enumerators, int, DvarValue, DvarLimits, char const*)>
  78e39c: b900a7e0     	str	w0, [sp, #0xa4]
  78e3a0: b940a7e0     	ldr	w0, [sp, #0xa4]
  78e3a4: 7100001f     	cmp	w0, #0x0
  78e3a8: 540000a1     	b.ne	0x78e3bc <GScr_LoadLevelScript()+0xcc>
  78e3ac: 900051a0     	adrp	x0, 0x11c2000 <NAN+0x4c0>
  78e3b0: 11294000     	add	w0, w0, #0xa50
  78e3b4: b900bfe0     	str	w0, [sp, #0xbc]
  78e3b8: 1400001a     	b	0x78e420 <GScr_LoadLevelScript()+0x130>
  78e3bc: b940a7e0     	ldr	w0, [sp, #0xa4]
  78e3c0: b9401000     	ldr	w0, [x0, #0x10]
  78e3c4: 71001c1f     	cmp	w0, #0x7
  78e3c8: 54000261     	b.ne	0x78e414 <GScr_LoadLevelScript()+0x124>
  78e3cc: b940a7e0     	ldr	w0, [sp, #0xa4]
  78e3d0: b9404800     	ldr	w0, [x0, #0x48]
  78e3d4: 7100001f     	cmp	w0, #0x0
  78e3d8: 540000a1     	b.ne	0x78e3ec <GScr_LoadLevelScript()+0xfc>
  78e3dc: 900051a0     	adrp	x0, 0x11c2000 <NAN+0x4c0>
  78e3e0: 11294000     	add	w0, w0, #0xa50
  78e3e4: b900bfe0     	str	w0, [sp, #0xbc]
  78e3e8: 1400000e     	b	0x78e420 <GScr_LoadLevelScript()+0x130>
  78e3ec: b940a7e0     	ldr	w0, [sp, #0xa4]
  78e3f0: b9404c01     	ldr	w1, [x0, #0x4c]
  78e3f4: b940a7e0     	ldr	w0, [sp, #0xa4]
  78e3f8: b9401800     	ldr	w0, [x0, #0x18]
  78e3fc: 531e7400     	lsl	w0, w0, #2
  78e400: 0b010000     	add	w0, w0, w1
  78e404: 2a0003e0     	mov	w0, w0
  78e408: b9400000     	ldr	w0, [x0]
  78e40c: b900bfe0     	str	w0, [sp, #0xbc]
  78e410: 14000004     	b	0x78e420 <GScr_LoadLevelScript()+0x130>
  78e414: b940a7e0     	ldr	w0, [sp, #0xa4]
  78e418: b9401800     	ldr	w0, [x0, #0x18]
  78e41c: b900bfe0     	str	w0, [sp, #0xbc]
  78e420: b940bfe0     	ldr	w0, [sp, #0xbc]
  78e424: 910063e4     	add	x4, sp, #0x18
  78e428: 2a0003e3     	mov	w3, w0
  78e42c: 900051a0     	adrp	x0, 0x11c2000 <NAN+0x4c0>
  78e430: 1129e002     	add	w2, w0, #0xa78
  78e434: 52800801     	mov	w1, #0x40               // =64
  78e438: 2a0403e0     	mov	w0, w4
  78e43c: 97e82329     	bl	0x1970e0 <int Com_sprintf<char*, int, char const*, int>(char*, int, char const*, int)>
  78e440: d0008b80     	adrp	x0, 0x1900000 <_GLOBAL_OFFSET_TABLE_+0x3a98>
  78e444: b9405800     	ldr	w0, [x0, #0x58]
  78e448: b9400000     	ldr	w0, [x0]
  78e44c: f100001f     	cmp	x0, #0x0
  78e450: 54000101     	b.ne	0x78e470 <GScr_LoadLevelScript()+0x180>
  78e454: d503201f     	nop
  78e458: 14000002     	b	0x78e460 <GScr_LoadLevelScript()+0x170>
  78e45c: d503201f     	nop
  78e460: f0008b60     	adrp	x0, 0x18fd000 <_GLOBAL_OFFSET_TABLE_+0xa98>
  78e464: b9483000     	ldr	w0, [x0, #0x830]
  78e468: b900001f     	str	wzr, [x0]
  78e46c: 14000029     	b	0x78e510 <GScr_LoadLevelScript()+0x220>
  78e470: d0008b80     	adrp	x0, 0x1900000 <_GLOBAL_OFFSET_TABLE_+0x3a98>
  78e474: b9405800     	ldr	w0, [x0, #0x58]
  78e478: b9400000     	ldr	w0, [x0]
  78e47c: b9401000     	ldr	w0, [x0, #0x10]
  78e480: 7100041f     	cmp	w0, #0x1
  78e484: 540000e1     	b.ne	0x78e4a0 <GScr_LoadLevelScript()+0x1b0>
  78e488: d0008b80     	adrp	x0, 0x1900000 <_GLOBAL_OFFSET_TABLE_+0x3a98>
  78e48c: b9405800     	ldr	w0, [x0, #0x58]
  78e490: b9400000     	ldr	w0, [x0]
  78e494: 39406000     	ldrb	w0, [x0, #0x18]
  78e498: 3902efe0     	strb	w0, [sp, #0xbb]
  78e49c: 1400000c     	b	0x78e4cc <GScr_LoadLevelScript()+0x1dc>
  78e4a0: d0008b80     	adrp	x0, 0x1900000 <_GLOBAL_OFFSET_TABLE_+0x3a98>
  78e4a4: b9405800     	ldr	w0, [x0, #0x58]
  78e4a8: b9400000     	ldr	w0, [x0]
  78e4ac: b9401800     	ldr	w0, [x0, #0x18]
  78e4b0: 941163f7     	bl	0xbe748c <atoi(char*)>
  78e4b4: b900a3e0     	str	w0, [sp, #0xa0]
  78e4b8: b940a3e0     	ldr	w0, [sp, #0xa0]
  78e4bc: 7100001f     	cmp	w0, #0x0
  78e4c0: 1a9f07e0     	cset	w0, ne
  78e4c4: 12001c00     	and	w0, w0, #0xff
  78e4c8: 3902efe0     	strb	w0, [sp, #0xbb]
  78e4cc: 39c2efe0     	ldrsb	w0, [sp, #0xbb]
  78e4d0: 7100001f     	cmp	w0, #0x0
  78e4d4: 54fffc40     	b.eq	0x78e45c <GScr_LoadLevelScript()+0x16c>
  78e4d8: 910063e0     	add	x0, sp, #0x18
  78e4dc: 2a0003e1     	mov	w1, w0
  78e4e0: 52800000     	mov	w0, #0x0                // =0
  78e4e4: 9405ce4d     	bl	0x901e18 <Scr_LoadScriptInternal(int, char*)>
  78e4e8: 910063e1     	add	x1, sp, #0x18
  78e4ec: 52800003     	mov	w3, #0x0                // =0
  78e4f0: 900051a0     	adrp	x0, 0x11c2000 <NAN+0x4c0>
  78e4f4: 112a2002     	add	w2, w0, #0xa88
  78e4f8: 52800000     	mov	w0, #0x0                // =0
  78e4fc: 9405dfbd     	bl	0x9063f0 <Scr_GetFunctionHandle(int, char*, char*, unsigned int*)>
  78e500: 2a0003e1     	mov	w1, w0
  78e504: f0008b60     	adrp	x0, 0x18fd000 <_GLOBAL_OFFSET_TABLE_+0xa98>
  78e508: b9483000     	ldr	w0, [x0, #0x830]
  78e50c: b9000001     	str	w1, [x0]
  78e510: d0008b80     	adrp	x0, 0x1900000 <_GLOBAL_OFFSET_TABLE_+0x3a98>
  78e514: b9405800     	ldr	w0, [x0, #0x58]
  78e518: b9400000     	ldr	w0, [x0]
  78e51c: f100001f     	cmp	x0, #0x0
  78e520: 54000101     	b.ne	0x78e540 <GScr_LoadLevelScript()+0x250>
  78e524: d503201f     	nop
  78e528: 14000002     	b	0x78e530 <GScr_LoadLevelScript()+0x240>
  78e52c: d503201f     	nop
  78e530: f0008b60     	adrp	x0, 0x18fd000 <_GLOBAL_OFFSET_TABLE_+0xa98>
  78e534: b9483000     	ldr	w0, [x0, #0x830]
  78e538: b900041f     	str	wzr, [x0, #0x4]
  78e53c: 14000029     	b	0x78e5e0 <GScr_LoadLevelScript()+0x2f0>
  78e540: d0008b80     	adrp	x0, 0x1900000 <_GLOBAL_OFFSET_TABLE_+0x3a98>
  78e544: b9405800     	ldr	w0, [x0, #0x58]
  78e548: b9400000     	ldr	w0, [x0]
  78e54c: b9401000     	ldr	w0, [x0, #0x10]
  78e550: 7100041f     	cmp	w0, #0x1
  78e554: 540000e1     	b.ne	0x78e570 <GScr_LoadLevelScript()+0x280>
  78e558: d0008b80     	adrp	x0, 0x1900000 <_GLOBAL_OFFSET_TABLE_+0x3a98>
  78e55c: b9405800     	ldr	w0, [x0, #0x58]
  78e560: b9400000     	ldr	w0, [x0]
  78e564: 39406000     	ldrb	w0, [x0, #0x18]
  78e568: 3902efe0     	strb	w0, [sp, #0xbb]
  78e56c: 1400000c     	b	0x78e59c <GScr_LoadLevelScript()+0x2ac>
  78e570: d0008b80     	adrp	x0, 0x1900000 <_GLOBAL_OFFSET_TABLE_+0x3a98>
  78e574: b9405800     	ldr	w0, [x0, #0x58]
  78e578: b9400000     	ldr	w0, [x0]
  78e57c: b9401800     	ldr	w0, [x0, #0x18]
  78e580: 941163c3     	bl	0xbe748c <atoi(char*)>
  78e584: b900a3e0     	str	w0, [sp, #0xa0]
  78e588: b940a3e0     	ldr	w0, [sp, #0xa0]
  78e58c: 7100001f     	cmp	w0, #0x0
  78e590: 1a9f07e0     	cset	w0, ne
  78e594: 12001c00     	and	w0, w0, #0xff
  78e598: 3902efe0     	strb	w0, [sp, #0xbb]
  78e59c: 39c2efe0     	ldrsb	w0, [sp, #0xbb]
  78e5a0: 7100001f     	cmp	w0, #0x0
  78e5a4: 54fffc40     	b.eq	0x78e52c <GScr_LoadLevelScript()+0x23c>
  78e5a8: 910063e0     	add	x0, sp, #0x18
  78e5ac: 2a0003e1     	mov	w1, w0
  78e5b0: 52800000     	mov	w0, #0x0                // =0
  78e5b4: 9405ce19     	bl	0x901e18 <Scr_LoadScriptInternal(int, char*)>
  78e5b8: 910063e1     	add	x1, sp, #0x18
  78e5bc: 52800003     	mov	w3, #0x0                // =0
  78e5c0: 900051a0     	adrp	x0, 0x11c2000 <NAN+0x4c0>
  78e5c4: 112a8002     	add	w2, w0, #0xaa0
  78e5c8: 52800000     	mov	w0, #0x0                // =0
  78e5cc: 9405df89     	bl	0x9063f0 <Scr_GetFunctionHandle(int, char*, char*, unsigned int*)>
  78e5d0: 2a0003e1     	mov	w1, w0
  78e5d4: f0008b60     	adrp	x0, 0x18fd000 <_GLOBAL_OFFSET_TABLE_+0xa98>
  78e5d8: b9483000     	ldr	w0, [x0, #0x830]
  78e5dc: b9000401     	str	w1, [x0, #0x4]
  78e5e0: 940a8d5f     	bl	0xa31b5c <G_ExitAfterConnectPaths()>
  78e5e4: 39027fe0     	strb	w0, [sp, #0x9f]
  78e5e8: 39427fe0     	ldrb	w0, [sp, #0x9f]
  78e5ec: 12000000     	and	w0, w0, #0x1
  78e5f0: 7100001f     	cmp	w0, #0x0
  78e5f4: 54001a21     	b.ne	0x78e938 <GScr_LoadLevelScript()+0x648>
  78e5f8: f0008b80     	adrp	x0, 0x1901000 <_GLOBAL_OFFSET_TABLE_+0x4a98>
  78e5fc: b9419000     	ldr	w0, [x0, #0x190]
  78e600: b9400000     	ldr	w0, [x0]
  78e604: 12001c00     	and	w0, w0, #0xff
  78e608: 121c0000     	and	w0, w0, #0x10
  78e60c: 7100001f     	cmp	w0, #0x0
  78e610: 54001981     	b.ne	0x78e940 <GScr_LoadLevelScript()+0x650>
  78e614: f0008b60     	adrp	x0, 0x18fd000 <_GLOBAL_OFFSET_TABLE_+0xa98>
  78e618: b9483000     	ldr	w0, [x0, #0x830]
  78e61c: b900101f     	str	wzr, [x0, #0x10]
  78e620: f0008b60     	adrp	x0, 0x18fd000 <_GLOBAL_OFFSET_TABLE_+0xa98>
  78e624: b9483000     	ldr	w0, [x0, #0x830]
  78e628: b900141f     	str	wzr, [x0, #0x14]
  78e62c: b940a7e0     	ldr	w0, [sp, #0xa4]
  78e630: 7100001f     	cmp	w0, #0x0
  78e634: 540000a1     	b.ne	0x78e648 <GScr_LoadLevelScript()+0x358>
  78e638: 900051a0     	adrp	x0, 0x11c2000 <NAN+0x4c0>
  78e63c: 11294000     	add	w0, w0, #0xa50
  78e640: b900bfe0     	str	w0, [sp, #0xbc]
  78e644: 1400001a     	b	0x78e6ac <GScr_LoadLevelScript()+0x3bc>
  78e648: b940a7e0     	ldr	w0, [sp, #0xa4]
  78e64c: b9401000     	ldr	w0, [x0, #0x10]
  78e650: 71001c1f     	cmp	w0, #0x7
  78e654: 54000261     	b.ne	0x78e6a0 <GScr_LoadLevelScript()+0x3b0>
  78e658: b940a7e0     	ldr	w0, [sp, #0xa4]
  78e65c: b9404800     	ldr	w0, [x0, #0x48]
  78e660: 7100001f     	cmp	w0, #0x0
  78e664: 540000a1     	b.ne	0x78e678 <GScr_LoadLevelScript()+0x388>
  78e668: 900051a0     	adrp	x0, 0x11c2000 <NAN+0x4c0>
  78e66c: 11294000     	add	w0, w0, #0xa50
  78e670: b900bfe0     	str	w0, [sp, #0xbc]
  78e674: 1400000e     	b	0x78e6ac <GScr_LoadLevelScript()+0x3bc>
  78e678: b940a7e0     	ldr	w0, [sp, #0xa4]
  78e67c: b9404c01     	ldr	w1, [x0, #0x4c]
  78e680: b940a7e0     	ldr	w0, [sp, #0xa4]
  78e684: b9401800     	ldr	w0, [x0, #0x18]
  78e688: 531e7400     	lsl	w0, w0, #2
  78e68c: 0b010000     	add	w0, w0, w1
  78e690: 2a0003e0     	mov	w0, w0
  78e694: b9400000     	ldr	w0, [x0]
  78e698: b900bfe0     	str	w0, [sp, #0xbc]
  78e69c: 14000004     	b	0x78e6ac <GScr_LoadLevelScript()+0x3bc>
  78e6a0: b940a7e0     	ldr	w0, [sp, #0xa4]
  78e6a4: b9401800     	ldr	w0, [x0, #0x18]
  78e6a8: b900bfe0     	str	w0, [sp, #0xbc]
  78e6ac: 52800021     	mov	w1, #0x1                // =1
  78e6b0: b940bfe0     	ldr	w0, [sp, #0xbc]
  78e6b4: 97fb1ef9     	bl	0x656298 <Com_FactionLookup(char*, int)>
  78e6b8: b900bfe0     	str	w0, [sp, #0xbc]
  78e6bc: b940bfe0     	ldr	w0, [sp, #0xbc]
  78e6c0: 7100001f     	cmp	w0, #0x0
  78e6c4: 54000760     	b.eq	0x78e7b0 <GScr_LoadLevelScript()+0x4c0>
  78e6c8: b940bfe0     	ldr	w0, [sp, #0xbc]
  78e6cc: 910063e4     	add	x4, sp, #0x18
  78e6d0: 2a0003e3     	mov	w3, w0
  78e6d4: 900051a0     	adrp	x0, 0x11c2000 <NAN+0x4c0>
  78e6d8: 112aa002     	add	w2, w0, #0xaa8
  78e6dc: 52800801     	mov	w1, #0x40               // =64
  78e6e0: 2a0403e0     	mov	w0, w4
  78e6e4: 97e8227f     	bl	0x1970e0 <int Com_sprintf<char*, int, char const*, int>(char*, int, char const*, int)>
  78e6e8: d0008b80     	adrp	x0, 0x1900000 <_GLOBAL_OFFSET_TABLE_+0x3a98>
  78e6ec: b9405800     	ldr	w0, [x0, #0x58]
  78e6f0: b9400000     	ldr	w0, [x0]
  78e6f4: f100001f     	cmp	x0, #0x0
  78e6f8: 54000540     	b.eq	0x78e7a0 <GScr_LoadLevelScript()+0x4b0>
  78e6fc: d0008b80     	adrp	x0, 0x1900000 <_GLOBAL_OFFSET_TABLE_+0x3a98>
  78e700: b9405800     	ldr	w0, [x0, #0x58]
  78e704: b9400000     	ldr	w0, [x0]
  78e708: b9401000     	ldr	w0, [x0, #0x10]
  78e70c: 7100041f     	cmp	w0, #0x1
  78e710: 540000e1     	b.ne	0x78e72c <GScr_LoadLevelScript()+0x43c>
  78e714: d0008b80     	adrp	x0, 0x1900000 <_GLOBAL_OFFSET_TABLE_+0x3a98>
  78e718: b9405800     	ldr	w0, [x0, #0x58]
  78e71c: b9400000     	ldr	w0, [x0]
  78e720: 39406000     	ldrb	w0, [x0, #0x18]
  78e724: 3902efe0     	strb	w0, [sp, #0xbb]
  78e728: 1400000c     	b	0x78e758 <GScr_LoadLevelScript()+0x468>
  78e72c: d0008b80     	adrp	x0, 0x1900000 <_GLOBAL_OFFSET_TABLE_+0x3a98>
  78e730: b9405800     	ldr	w0, [x0, #0x58]
  78e734: b9400000     	ldr	w0, [x0]
  78e738: b9401800     	ldr	w0, [x0, #0x18]
  78e73c: 94116354     	bl	0xbe748c <atoi(char*)>
  78e740: b900a3e0     	str	w0, [sp, #0xa0]
  78e744: b940a3e0     	ldr	w0, [sp, #0xa0]
  78e748: 7100001f     	cmp	w0, #0x0
  78e74c: 1a9f07e0     	cset	w0, ne
  78e750: 12001c00     	and	w0, w0, #0xff
  78e754: 3902efe0     	strb	w0, [sp, #0xbb]
  78e758: 39c2efe0     	ldrsb	w0, [sp, #0xbb]
  78e75c: 7100001f     	cmp	w0, #0x0
  78e760: 54000200     	b.eq	0x78e7a0 <GScr_LoadLevelScript()+0x4b0>
  78e764: 910063e0     	add	x0, sp, #0x18
  78e768: 2a0003e1     	mov	w1, w0
  78e76c: 52800000     	mov	w0, #0x0                // =0
  78e770: 9405cdaa     	bl	0x901e18 <Scr_LoadScriptInternal(int, char*)>
  78e774: 910063e1     	add	x1, sp, #0x18
  78e778: 52800003     	mov	w3, #0x0                // =0
  78e77c: 900051a0     	adrp	x0, 0x11c2000 <NAN+0x4c0>
  78e780: 112a8002     	add	w2, w0, #0xaa0
  78e784: 52800000     	mov	w0, #0x0                // =0
  78e788: 9405df1a     	bl	0x9063f0 <Scr_GetFunctionHandle(int, char*, char*, unsigned int*)>
  78e78c: 2a0003e1     	mov	w1, w0
  78e790: f0008b60     	adrp	x0, 0x18fd000 <_GLOBAL_OFFSET_TABLE_+0xa98>
  78e794: b9483000     	ldr	w0, [x0, #0x830]
  78e798: b9001001     	str	w1, [x0, #0x10]
  78e79c: 14000006     	b	0x78e7b4 <GScr_LoadLevelScript()+0x4c4>
  78e7a0: f0008b60     	adrp	x0, 0x18fd000 <_GLOBAL_OFFSET_TABLE_+0xa98>
  78e7a4: b9483000     	ldr	w0, [x0, #0x830]
  78e7a8: b900101f     	str	wzr, [x0, #0x10]
  78e7ac: 14000002     	b	0x78e7b4 <GScr_LoadLevelScript()+0x4c4>
  78e7b0: d503201f     	nop
  78e7b4: b940a7e0     	ldr	w0, [sp, #0xa4]
  78e7b8: 7100001f     	cmp	w0, #0x0
  78e7bc: 540000a1     	b.ne	0x78e7d0 <GScr_LoadLevelScript()+0x4e0>
  78e7c0: 900051a0     	adrp	x0, 0x11c2000 <NAN+0x4c0>
  78e7c4: 11294000     	add	w0, w0, #0xa50
  78e7c8: b900bfe0     	str	w0, [sp, #0xbc]
  78e7cc: 1400001a     	b	0x78e834 <GScr_LoadLevelScript()+0x544>
  78e7d0: b940a7e0     	ldr	w0, [sp, #0xa4]
  78e7d4: b9401000     	ldr	w0, [x0, #0x10]
  78e7d8: 71001c1f     	cmp	w0, #0x7
  78e7dc: 54000261     	b.ne	0x78e828 <GScr_LoadLevelScript()+0x538>
  78e7e0: b940a7e0     	ldr	w0, [sp, #0xa4]
  78e7e4: b9404800     	ldr	w0, [x0, #0x48]
  78e7e8: 7100001f     	cmp	w0, #0x0
  78e7ec: 540000a1     	b.ne	0x78e800 <GScr_LoadLevelScript()+0x510>
  78e7f0: 900051a0     	adrp	x0, 0x11c2000 <NAN+0x4c0>
  78e7f4: 11294000     	add	w0, w0, #0xa50
  78e7f8: b900bfe0     	str	w0, [sp, #0xbc]
  78e7fc: 1400000e     	b	0x78e834 <GScr_LoadLevelScript()+0x544>
  78e800: b940a7e0     	ldr	w0, [sp, #0xa4]
  78e804: b9404c01     	ldr	w1, [x0, #0x4c]
  78e808: b940a7e0     	ldr	w0, [sp, #0xa4]
  78e80c: b9401800     	ldr	w0, [x0, #0x18]
  78e810: 531e7400     	lsl	w0, w0, #2
  78e814: 0b010000     	add	w0, w0, w1
  78e818: 2a0003e0     	mov	w0, w0
  78e81c: b9400000     	ldr	w0, [x0]
  78e820: b900bfe0     	str	w0, [sp, #0xbc]
  78e824: 14000004     	b	0x78e834 <GScr_LoadLevelScript()+0x544>
  78e828: b940a7e0     	ldr	w0, [sp, #0xa4]
  78e82c: b9401800     	ldr	w0, [x0, #0x18]
  78e830: b900bfe0     	str	w0, [sp, #0xbc]
  78e834: 52800041     	mov	w1, #0x2                // =2
  78e838: b940bfe0     	ldr	w0, [sp, #0xbc]
  78e83c: 97fb1e97     	bl	0x656298 <Com_FactionLookup(char*, int)>
  78e840: b900bfe0     	str	w0, [sp, #0xbc]
  78e844: b940bfe0     	ldr	w0, [sp, #0xbc]
  78e848: 7100001f     	cmp	w0, #0x0
  78e84c: 540007e0     	b.eq	0x78e948 <GScr_LoadLevelScript()+0x658>
  78e850: b940bfe0     	ldr	w0, [sp, #0xbc]
  78e854: 910063e4     	add	x4, sp, #0x18
  78e858: 2a0003e3     	mov	w3, w0
  78e85c: 900051a0     	adrp	x0, 0x11c2000 <NAN+0x4c0>
  78e860: 112aa002     	add	w2, w0, #0xaa8
  78e864: 52800801     	mov	w1, #0x40               // =64
  78e868: 2a0403e0     	mov	w0, w4
  78e86c: 97e8221d     	bl	0x1970e0 <int Com_sprintf<char*, int, char const*, int>(char*, int, char const*, int)>
  78e870: d0008b80     	adrp	x0, 0x1900000 <_GLOBAL_OFFSET_TABLE_+0x3a98>
  78e874: b9405800     	ldr	w0, [x0, #0x58]
  78e878: b9400000     	ldr	w0, [x0]
  78e87c: f100001f     	cmp	x0, #0x0
  78e880: 54000540     	b.eq	0x78e928 <GScr_LoadLevelScript()+0x638>
  78e884: d0008b80     	adrp	x0, 0x1900000 <_GLOBAL_OFFSET_TABLE_+0x3a98>
  78e888: b9405800     	ldr	w0, [x0, #0x58]
  78e88c: b9400000     	ldr	w0, [x0]
  78e890: b9401000     	ldr	w0, [x0, #0x10]
  78e894: 7100041f     	cmp	w0, #0x1
  78e898: 540000e1     	b.ne	0x78e8b4 <GScr_LoadLevelScript()+0x5c4>
  78e89c: d0008b80     	adrp	x0, 0x1900000 <_GLOBAL_OFFSET_TABLE_+0x3a98>
  78e8a0: b9405800     	ldr	w0, [x0, #0x58]
  78e8a4: b9400000     	ldr	w0, [x0]
  78e8a8: 39406000     	ldrb	w0, [x0, #0x18]
  78e8ac: 3902efe0     	strb	w0, [sp, #0xbb]
  78e8b0: 1400000c     	b	0x78e8e0 <GScr_LoadLevelScript()+0x5f0>
  78e8b4: d0008b80     	adrp	x0, 0x1900000 <_GLOBAL_OFFSET_TABLE_+0x3a98>
  78e8b8: b9405800     	ldr	w0, [x0, #0x58]
  78e8bc: b9400000     	ldr	w0, [x0]
  78e8c0: b9401800     	ldr	w0, [x0, #0x18]
  78e8c4: 941162f2     	bl	0xbe748c <atoi(char*)>
  78e8c8: b900a3e0     	str	w0, [sp, #0xa0]
  78e8cc: b940a3e0     	ldr	w0, [sp, #0xa0]
  78e8d0: 7100001f     	cmp	w0, #0x0
  78e8d4: 1a9f07e0     	cset	w0, ne
  78e8d8: 12001c00     	and	w0, w0, #0xff
  78e8dc: 3902efe0     	strb	w0, [sp, #0xbb]
  78e8e0: 39c2efe0     	ldrsb	w0, [sp, #0xbb]
  78e8e4: 7100001f     	cmp	w0, #0x0
  78e8e8: 54000200     	b.eq	0x78e928 <GScr_LoadLevelScript()+0x638>
  78e8ec: 910063e0     	add	x0, sp, #0x18
  78e8f0: 2a0003e1     	mov	w1, w0
  78e8f4: 52800000     	mov	w0, #0x0                // =0
  78e8f8: 9405cd48     	bl	0x901e18 <Scr_LoadScriptInternal(int, char*)>
  78e8fc: 910063e1     	add	x1, sp, #0x18
  78e900: 52800003     	mov	w3, #0x0                // =0
  78e904: 900051a0     	adrp	x0, 0x11c2000 <NAN+0x4c0>
  78e908: 112a8002     	add	w2, w0, #0xaa0
  78e90c: 52800000     	mov	w0, #0x0                // =0
  78e910: 9405deb8     	bl	0x9063f0 <Scr_GetFunctionHandle(int, char*, char*, unsigned int*)>
  78e914: 2a0003e1     	mov	w1, w0
  78e918: f0008b60     	adrp	x0, 0x18fd000 <_GLOBAL_OFFSET_TABLE_+0xa98>
  78e91c: b9483000     	ldr	w0, [x0, #0x830]
  78e920: b9001401     	str	w1, [x0, #0x14]
  78e924: 1400000a     	b	0x78e94c <GScr_LoadLevelScript()+0x65c>
  78e928: f0008b60     	adrp	x0, 0x18fd000 <_GLOBAL_OFFSET_TABLE_+0xa98>
  78e92c: b9483000     	ldr	w0, [x0, #0x830]
  78e930: b900141f     	str	wzr, [x0, #0x14]
  78e934: 14000006     	b	0x78e94c <GScr_LoadLevelScript()+0x65c>
  78e938: d503201f     	nop
  78e93c: 14000004     	b	0x78e94c <GScr_LoadLevelScript()+0x65c>
  78e940: d503201f     	nop
  78e944: 14000002     	b	0x78e94c <GScr_LoadLevelScript()+0x65c>
  78e948: d503201f     	nop
  78e94c: a8cc7bfd     	ldp	x29, x30, [sp], #0xc0
  78e950: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

00a59d7c <Helicopter_GetMethod(char**, int*, int*)>:
  a59d7c: d100c3ff     	sub	sp, sp, #0x30
  a59d80: b9000fe0     	str	w0, [sp, #0xc]
  a59d84: b9000be1     	str	w1, [sp, #0x8]
  a59d88: b90007e2     	str	w2, [sp, #0x4]
  a59d8c: b9001fff     	str	wzr, [sp, #0x1c]
  a59d90: b90023ff     	str	wzr, [sp, #0x20]
  a59d94: 90007561     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a59d98: b942b821     	ldr	w1, [x1, #0x2b8]
  a59d9c: b94023e0     	ldr	w0, [sp, #0x20]
  a59da0: 0b000020     	add	w0, w1, w0
  a59da4: 2a0003e0     	mov	w0, w0
  a59da8: b9400000     	ldr	w0, [x0]
  a59dac: b90027e0     	str	w0, [sp, #0x24]
  a59db0: b9400fe0     	ldr	w0, [sp, #0xc]
  a59db4: b9400000     	ldr	w0, [x0]
  a59db8: b9002fe0     	str	w0, [sp, #0x2c]
  a59dbc: b9402fe0     	ldr	w0, [sp, #0x2c]
  a59dc0: 39400000     	ldrb	w0, [x0]
  a59dc4: 39006be0     	strb	w0, [sp, #0x1a]
  a59dc8: b94027e0     	ldr	w0, [sp, #0x24]
  a59dcc: 39400000     	ldrb	w0, [x0]
  a59dd0: 39406be1     	ldrb	w1, [sp, #0x1a]
  a59dd4: 6b00003f     	cmp	w1, w0
  a59dd8: 1a9f27e0     	cset	w0, lo
  a59ddc: 39006fe0     	strb	w0, [sp, #0x1b]
  a59de0: b94027e0     	ldr	w0, [sp, #0x24]
  a59de4: 39400000     	ldrb	w0, [x0]
  a59de8: 39406be1     	ldrb	w1, [sp, #0x1a]
  a59dec: 6b00003f     	cmp	w1, w0
  a59df0: 54000160     	b.eq	0xa59e1c <Helicopter_GetMethod(char**, int*, int*)+0xa0>
  a59df4: d503201f     	nop
  a59df8: 14000002     	b	0xa59e00 <Helicopter_GetMethod(char**, int*, int*)+0x84>
  a59dfc: d503201f     	nop
  a59e00: 39406fe1     	ldrb	w1, [sp, #0x1b]
  a59e04: 39406fe0     	ldrb	w0, [sp, #0x1b]
  a59e08: 0b000020     	add	w0, w1, w0
  a59e0c: 52800021     	mov	w1, #0x1                // =1
  a59e10: 4b000020     	sub	w0, w1, w0
  a59e14: b9002be0     	str	w0, [sp, #0x28]
  a59e18: 14000022     	b	0xa59ea0 <Helicopter_GetMethod(char**, int*, int*)+0x124>
  a59e1c: 39406be0     	ldrb	w0, [sp, #0x1a]
  a59e20: 7100001f     	cmp	w0, #0x0
  a59e24: 540003a0     	b.eq	0xa59e98 <Helicopter_GetMethod(char**, int*, int*)+0x11c>
  a59e28: b9402fe0     	ldr	w0, [sp, #0x2c]
  a59e2c: 39400400     	ldrb	w0, [x0, #0x1]
  a59e30: 39006be0     	strb	w0, [sp, #0x1a]
  a59e34: b94027e0     	ldr	w0, [sp, #0x24]
  a59e38: 11000400     	add	w0, w0, #0x1
  a59e3c: 2a0003e0     	mov	w0, w0
  a59e40: 39400000     	ldrb	w0, [x0]
  a59e44: 39406be1     	ldrb	w1, [sp, #0x1a]
  a59e48: 6b00003f     	cmp	w1, w0
  a59e4c: 1a9f27e0     	cset	w0, lo
  a59e50: 39006fe0     	strb	w0, [sp, #0x1b]
  a59e54: b94027e0     	ldr	w0, [sp, #0x24]
  a59e58: 11000400     	add	w0, w0, #0x1
  a59e5c: 2a0003e0     	mov	w0, w0
  a59e60: 39400000     	ldrb	w0, [x0]
  a59e64: 39406be1     	ldrb	w1, [sp, #0x1a]
  a59e68: 6b00003f     	cmp	w1, w0
  a59e6c: 54fffc81     	b.ne	0xa59dfc <Helicopter_GetMethod(char**, int*, int*)+0x80>
  a59e70: b9402fe0     	ldr	w0, [sp, #0x2c]
  a59e74: 11000800     	add	w0, w0, #0x2
  a59e78: b9002fe0     	str	w0, [sp, #0x2c]
  a59e7c: b94027e0     	ldr	w0, [sp, #0x24]
  a59e80: 11000800     	add	w0, w0, #0x2
  a59e84: b90027e0     	str	w0, [sp, #0x24]
  a59e88: 39406be0     	ldrb	w0, [sp, #0x1a]
  a59e8c: 7100001f     	cmp	w0, #0x0
  a59e90: 54fff961     	b.ne	0xa59dbc <Helicopter_GetMethod(char**, int*, int*)+0x40>
  a59e94: 14000002     	b	0xa59e9c <Helicopter_GetMethod(char**, int*, int*)+0x120>
  a59e98: d503201f     	nop
  a59e9c: b9002bff     	str	wzr, [sp, #0x28]
  a59ea0: b9402be0     	ldr	w0, [sp, #0x28]
  a59ea4: 7100001f     	cmp	w0, #0x0
  a59ea8: 54000661     	b.ne	0xa59f74 <Helicopter_GetMethod(char**, int*, int*)+0x1f8>
  a59eac: 90007562     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a59eb0: b942b842     	ldr	w2, [x2, #0x2b8]
  a59eb4: b9401fe1     	ldr	w1, [sp, #0x1c]
  a59eb8: 2a0103e0     	mov	w0, w1
  a59ebc: 531f7800     	lsl	w0, w0, #1
  a59ec0: 0b010000     	add	w0, w0, w1
  a59ec4: 531d7000     	lsl	w0, w0, #3
  a59ec8: 93407c00     	sxtw	x0, w0
  a59ecc: 8b000040     	add	x0, x2, x0
  a59ed0: b9400800     	ldr	w0, [x0, #0x8]
  a59ed4: b9002be0     	str	w0, [sp, #0x28]
  a59ed8: 90007562     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a59edc: b942b842     	ldr	w2, [x2, #0x2b8]
  a59ee0: b9401fe1     	ldr	w1, [sp, #0x1c]
  a59ee4: 2a0103e0     	mov	w0, w1
  a59ee8: 531f7800     	lsl	w0, w0, #1
  a59eec: 0b010000     	add	w0, w0, w1
  a59ef0: 531d7000     	lsl	w0, w0, #3
  a59ef4: 93407c00     	sxtw	x0, w0
  a59ef8: b8606841     	ldr	w1, [x2, x0]
  a59efc: b9400fe0     	ldr	w0, [sp, #0xc]
  a59f00: b9000001     	str	w1, [x0]
  a59f04: b9400be0     	ldr	w0, [sp, #0x8]
  a59f08: b9402be1     	ldr	w1, [sp, #0x28]
  a59f0c: b9000001     	str	w1, [x0]
  a59f10: 90007562     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a59f14: b942b842     	ldr	w2, [x2, #0x2b8]
  a59f18: b9401fe1     	ldr	w1, [sp, #0x1c]
  a59f1c: 2a0103e0     	mov	w0, w1
  a59f20: 531f7800     	lsl	w0, w0, #1
  a59f24: 0b010000     	add	w0, w0, w1
  a59f28: 531d7000     	lsl	w0, w0, #3
  a59f2c: 11004000     	add	w0, w0, #0x10
  a59f30: 93407c00     	sxtw	x0, w0
  a59f34: b8606840     	ldr	w0, [x2, x0]
  a59f38: b90017e0     	str	w0, [sp, #0x14]
  a59f3c: 90007562     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a59f40: b942b842     	ldr	w2, [x2, #0x2b8]
  a59f44: b9401fe1     	ldr	w1, [sp, #0x1c]
  a59f48: 2a0103e0     	mov	w0, w1
  a59f4c: 531f7800     	lsl	w0, w0, #1
  a59f50: 0b010000     	add	w0, w0, w1
  a59f54: 531d7000     	lsl	w0, w0, #3
  a59f58: 93407c00     	sxtw	x0, w0
  a59f5c: 8b000040     	add	x0, x2, x0
  a59f60: b9400c01     	ldr	w1, [x0, #0xc]
  a59f64: b94007e0     	ldr	w0, [sp, #0x4]
  a59f68: b9000001     	str	w1, [x0]
  a59f6c: b94017e0     	ldr	w0, [sp, #0x14]
  a59f70: 1400000b     	b	0xa59f9c <Helicopter_GetMethod(char**, int*, int*)+0x220>
  a59f74: b94023e0     	ldr	w0, [sp, #0x20]
  a59f78: 11006000     	add	w0, w0, #0x18
  a59f7c: b90023e0     	str	w0, [sp, #0x20]
  a59f80: b9401fe0     	ldr	w0, [sp, #0x1c]
  a59f84: 11000400     	add	w0, w0, #0x1
  a59f88: b9001fe0     	str	w0, [sp, #0x1c]
  a59f8c: b94023e0     	ldr	w0, [sp, #0x20]
  a59f90: 710adc1f     	cmp	w0, #0x2b7
  a59f94: 54fff009     	b.ls	0xa59d94 <Helicopter_GetMethod(char**, int*, int*)+0x18>
  a59f98: d2800000     	mov	x0, #0x0                // =0
  a59f9c: 9100c3ff     	add	sp, sp, #0x30
  a59fa0: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

00664bc0 <Com_WriteConfigToFile(char*)>:
  664bc0: a9bd7bfd     	stp	x29, x30, [sp, #-0x30]!
  664bc4: 910003fd     	mov	x29, sp
  664bc8: b9001fe0     	str	w0, [sp, #0x1c]
  664bcc: 52800002     	mov	w2, #0x0                // =0
  664bd0: b0005a80     	adrp	x0, 0x11b5000 <NAN+0xc90>
  664bd4: 113c6001     	add	w1, w0, #0xf18
  664bd8: b9401fe0     	ldr	w0, [sp, #0x1c]
  664bdc: 9402bad2     	bl	0x713724 <FS_FOpenFileWriteToDirForThread(char*, char*, int)>
  664be0: b9002fe0     	str	w0, [sp, #0x2c]
  664be4: b9402fe0     	ldr	w0, [sp, #0x2c]
  664be8: 7100001f     	cmp	w0, #0x0
  664bec: 540000e1     	b.ne	0x664c08 <Com_WriteConfigToFile(char*)+0x48>
  664bf0: b9401fe2     	ldr	w2, [sp, #0x1c]
  664bf4: b0005a80     	adrp	x0, 0x11b5000 <NAN+0xc90>
  664bf8: 113c8001     	add	w1, w0, #0xf20
  664bfc: 52800140     	mov	w0, #0xa                // =10
  664c00: 940a4e79     	bl	0x8f85e4 <Com_Printf(int, char*, ...)>
  664c04: 1400000c     	b	0x664c34 <Com_WriteConfigToFile(char*)+0x74>
  664c08: b0005a80     	adrp	x0, 0x11b5000 <NAN+0xc90>
  664c0c: 113ce001     	add	w1, w0, #0xf38
  664c10: b9402fe0     	ldr	w0, [sp, #0x2c]
  664c14: 9409f132     	bl	0x8e10dc <FS_Printf(int, char*, ...)>
  664c18: b9402fe0     	ldr	w0, [sp, #0x2c]
  664c1c: 940d1a57     	bl	0x9ab578 <Dvar_WriteVariables(int)>
  664c20: b9402fe0     	ldr	w0, [sp, #0x2c]
  664c24: 940a607d     	bl	0x8fce18 <Con_WriteFilterConfigString(int)>
  664c28: b9402fe0     	ldr	w0, [sp, #0x2c]
  664c2c: 9409e80d     	bl	0x8dec60 <FS_FCloseFile(int)>
  664c30: d503201f     	nop
  664c34: a8c37bfd     	ldp	x29, x30, [sp], #0x30
  664c38: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

00641a18 <ClientScr_SetHeadshots(gclient_t*, client_fields_s*)>:
  641a18: a9bd7bfd     	stp	x29, x30, [sp, #-0x30]!
  641a1c: 910003fd     	mov	x29, sp
  641a20: b9001fe0     	str	w0, [sp, #0x1c]
  641a24: b9001be1     	str	w1, [sp, #0x18]
  641a28: 52800001     	mov	w1, #0x0                // =0
  641a2c: 52800000     	mov	w0, #0x0                // =0
  641a30: 940b82a6     	bl	0x9224c8 <Scr_GetInt(int, unsigned int)>
  641a34: b90027e0     	str	w0, [sp, #0x24]
  641a38: b9401fe0     	ldr	w0, [sp, #0x1c]
  641a3c: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  641a40: b94027e1     	ldr	w1, [sp, #0x24]
  641a44: b9166c01     	str	w1, [x0, #0x166c]
  641a48: b9002bff     	str	wzr, [sp, #0x28]
  641a4c: 90009621     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  641a50: b94e5821     	ldr	w1, [x1, #0xe58]
  641a54: 5285fb80     	mov	w0, #0x2fdc             // =12252
  641a58: 0b000020     	add	w0, w1, w0
  641a5c: b9002fe0     	str	w0, [sp, #0x2c]
  641a60: b9402fe0     	ldr	w0, [sp, #0x2c]
  641a64: b9400000     	ldr	w0, [x0]
  641a68: 7100481f     	cmp	w0, #0x12
  641a6c: 540002c1     	b.ne	0x641ac4 <ClientScr_SetHeadshots(gclient_t*, client_fields_s*)+0xac>
  641a70: b9402be0     	ldr	w0, [sp, #0x28]
  641a74: 7100001f     	cmp	w0, #0x0
  641a78: 5400014b     	b.lt	0x641aa0 <ClientScr_SetHeadshots(gclient_t*, client_fields_s*)+0x88>
  641a7c: b9401fe1     	ldr	w1, [sp, #0x1c]
  641a80: b9402be2     	ldr	w2, [sp, #0x28]
  641a84: 5282af00     	mov	w0, #0x1578             // =5496
  641a88: 0b000040     	add	w0, w2, w0
  641a8c: 531e7400     	lsl	w0, w0, #2
  641a90: 93407c00     	sxtw	x0, w0
  641a94: 8b000020     	add	x0, x1, x0
  641a98: b94027e1     	ldr	w1, [sp, #0x24]
  641a9c: b9000c01     	str	w1, [x0, #0xc]
  641aa0: b9402be0     	ldr	w0, [sp, #0x28]
  641aa4: 7100001f     	cmp	w0, #0x0
  641aa8: 54000041     	b.ne	0x641ab0 <ClientScr_SetHeadshots(gclient_t*, client_fields_s*)+0x98>
  641aac: 940fbd88     	bl	0xa310cc <CalculateRanks()>
  641ab0: b9401fe0     	ldr	w0, [sp, #0x1c]
  641ab4: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  641ab8: b94027e1     	ldr	w1, [sp, #0x24]
  641abc: b9160801     	str	w1, [x0, #0x1608]
  641ac0: 14000013     	b	0x641b0c <ClientScr_SetHeadshots(gclient_t*, client_fields_s*)+0xf4>
  641ac4: b9402fe0     	ldr	w0, [sp, #0x2c]
  641ac8: 11001000     	add	w0, w0, #0x4
  641acc: b9002fe0     	str	w0, [sp, #0x2c]
  641ad0: b9402be0     	ldr	w0, [sp, #0x28]
  641ad4: 11000400     	add	w0, w0, #0x1
  641ad8: b9002be0     	str	w0, [sp, #0x28]
  641adc: b9402fe1     	ldr	w1, [sp, #0x2c]
  641ae0: 90009622     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  641ae4: b94e5842     	ldr	w2, [x2, #0xe58]
  641ae8: 5285fe00     	mov	w0, #0x2ff0             // =12272
  641aec: 0b000040     	add	w0, w2, w0
  641af0: 6b00003f     	cmp	w1, w0
  641af4: 54fffb6b     	b.lt	0x641a60 <ClientScr_SetHeadshots(gclient_t*, client_fields_s*)+0x48>
  641af8: b9401fe0     	ldr	w0, [sp, #0x1c]
  641afc: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  641b00: b94027e1     	ldr	w1, [sp, #0x24]
  641b04: b9160801     	str	w1, [x0, #0x1608]
  641b08: d503201f     	nop
  641b0c: a8c37bfd     	ldp	x29, x30, [sp], #0x30
  641b10: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

00a5a1e0 <BuiltIn_GetCommonMethod(char**, int*, int*, int*)>:
  a5a1e0: d100c3ff     	sub	sp, sp, #0x30
  a5a1e4: b9000fe0     	str	w0, [sp, #0xc]
  a5a1e8: b9000be1     	str	w1, [sp, #0x8]
  a5a1ec: b90007e2     	str	w2, [sp, #0x4]
  a5a1f0: b90003e3     	str	w3, [sp]
  a5a1f4: b9001fff     	str	wzr, [sp, #0x1c]
  a5a1f8: b90023ff     	str	wzr, [sp, #0x20]
  a5a1fc: b0007521     	adrp	x1, 0x18ff000 <_GLOBAL_OFFSET_TABLE_+0x2a98>
  a5a200: b9451821     	ldr	w1, [x1, #0x518]
  a5a204: b94023e0     	ldr	w0, [sp, #0x20]
  a5a208: 0b000020     	add	w0, w1, w0
  a5a20c: 2a0003e0     	mov	w0, w0
  a5a210: b9400000     	ldr	w0, [x0]
  a5a214: b90027e0     	str	w0, [sp, #0x24]
  a5a218: b9400fe0     	ldr	w0, [sp, #0xc]
  a5a21c: b9400000     	ldr	w0, [x0]
  a5a220: b9002fe0     	str	w0, [sp, #0x2c]
  a5a224: b9402fe0     	ldr	w0, [sp, #0x2c]
  a5a228: 39400000     	ldrb	w0, [x0]
  a5a22c: 39006be0     	strb	w0, [sp, #0x1a]
  a5a230: b94027e0     	ldr	w0, [sp, #0x24]
  a5a234: 39400000     	ldrb	w0, [x0]
  a5a238: 39406be1     	ldrb	w1, [sp, #0x1a]
  a5a23c: 6b00003f     	cmp	w1, w0
  a5a240: 1a9f27e0     	cset	w0, lo
  a5a244: 39006fe0     	strb	w0, [sp, #0x1b]
  a5a248: b94027e0     	ldr	w0, [sp, #0x24]
  a5a24c: 39400000     	ldrb	w0, [x0]
  a5a250: 39406be1     	ldrb	w1, [sp, #0x1a]
  a5a254: 6b00003f     	cmp	w1, w0
  a5a258: 54000160     	b.eq	0xa5a284 <BuiltIn_GetCommonMethod(char**, int*, int*, int*)+0xa4>
  a5a25c: d503201f     	nop
  a5a260: 14000002     	b	0xa5a268 <BuiltIn_GetCommonMethod(char**, int*, int*, int*)+0x88>
  a5a264: d503201f     	nop
  a5a268: 39406fe1     	ldrb	w1, [sp, #0x1b]
  a5a26c: 39406fe0     	ldrb	w0, [sp, #0x1b]
  a5a270: 0b000020     	add	w0, w1, w0
  a5a274: 52800021     	mov	w1, #0x1                // =1
  a5a278: 4b000020     	sub	w0, w1, w0
  a5a27c: b9002be0     	str	w0, [sp, #0x28]
  a5a280: 14000022     	b	0xa5a308 <BuiltIn_GetCommonMethod(char**, int*, int*, int*)+0x128>
  a5a284: 39406be0     	ldrb	w0, [sp, #0x1a]
  a5a288: 7100001f     	cmp	w0, #0x0
  a5a28c: 540003a0     	b.eq	0xa5a300 <BuiltIn_GetCommonMethod(char**, int*, int*, int*)+0x120>
  a5a290: b9402fe0     	ldr	w0, [sp, #0x2c]
  a5a294: 39400400     	ldrb	w0, [x0, #0x1]
  a5a298: 39006be0     	strb	w0, [sp, #0x1a]
  a5a29c: b94027e0     	ldr	w0, [sp, #0x24]
  a5a2a0: 11000400     	add	w0, w0, #0x1
  a5a2a4: 2a0003e0     	mov	w0, w0
  a5a2a8: 39400000     	ldrb	w0, [x0]
  a5a2ac: 39406be1     	ldrb	w1, [sp, #0x1a]
  a5a2b0: 6b00003f     	cmp	w1, w0
  a5a2b4: 1a9f27e0     	cset	w0, lo
  a5a2b8: 39006fe0     	strb	w0, [sp, #0x1b]
  a5a2bc: b94027e0     	ldr	w0, [sp, #0x24]
  a5a2c0: 11000400     	add	w0, w0, #0x1
  a5a2c4: 2a0003e0     	mov	w0, w0
  a5a2c8: 39400000     	ldrb	w0, [x0]
  a5a2cc: 39406be1     	ldrb	w1, [sp, #0x1a]
  a5a2d0: 6b00003f     	cmp	w1, w0
  a5a2d4: 54fffc81     	b.ne	0xa5a264 <BuiltIn_GetCommonMethod(char**, int*, int*, int*)+0x84>
  a5a2d8: b9402fe0     	ldr	w0, [sp, #0x2c]
  a5a2dc: 11000800     	add	w0, w0, #0x2
  a5a2e0: b9002fe0     	str	w0, [sp, #0x2c]
  a5a2e4: b94027e0     	ldr	w0, [sp, #0x24]
  a5a2e8: 11000800     	add	w0, w0, #0x2
  a5a2ec: b90027e0     	str	w0, [sp, #0x24]
  a5a2f0: 39406be0     	ldrb	w0, [sp, #0x1a]
  a5a2f4: 7100001f     	cmp	w0, #0x0
  a5a2f8: 54fff961     	b.ne	0xa5a224 <BuiltIn_GetCommonMethod(char**, int*, int*, int*)+0x44>
  a5a2fc: 14000002     	b	0xa5a304 <BuiltIn_GetCommonMethod(char**, int*, int*, int*)+0x124>
  a5a300: d503201f     	nop
  a5a304: b9002bff     	str	wzr, [sp, #0x28]
  a5a308: b9402be0     	ldr	w0, [sp, #0x28]
  a5a30c: 7100001f     	cmp	w0, #0x0
  a5a310: 54000801     	b.ne	0xa5a410 <BuiltIn_GetCommonMethod(char**, int*, int*, int*)+0x230>
  a5a314: b0007522     	adrp	x2, 0x18ff000 <_GLOBAL_OFFSET_TABLE_+0x2a98>
  a5a318: b9451842     	ldr	w2, [x2, #0x518]
  a5a31c: b9401fe1     	ldr	w1, [sp, #0x1c]
  a5a320: 2a0103e0     	mov	w0, w1
  a5a324: 531f7800     	lsl	w0, w0, #1
  a5a328: 0b010000     	add	w0, w0, w1
  a5a32c: 531d7000     	lsl	w0, w0, #3
  a5a330: 11004000     	add	w0, w0, #0x10
  a5a334: 93407c00     	sxtw	x0, w0
  a5a338: 8b000040     	add	x0, x2, x0
  a5a33c: b9400400     	ldr	w0, [x0, #0x4]
  a5a340: b9002be0     	str	w0, [sp, #0x28]
  a5a344: b0007522     	adrp	x2, 0x18ff000 <_GLOBAL_OFFSET_TABLE_+0x2a98>
  a5a348: b9451842     	ldr	w2, [x2, #0x518]
  a5a34c: b9401fe1     	ldr	w1, [sp, #0x1c]
  a5a350: 2a0103e0     	mov	w0, w1
  a5a354: 531f7800     	lsl	w0, w0, #1
  a5a358: 0b010000     	add	w0, w0, w1
  a5a35c: 531d7000     	lsl	w0, w0, #3
  a5a360: 93407c00     	sxtw	x0, w0
  a5a364: b8606841     	ldr	w1, [x2, x0]
  a5a368: b9400fe0     	ldr	w0, [sp, #0xc]
  a5a36c: b9000001     	str	w1, [x0]
  a5a370: b9400be0     	ldr	w0, [sp, #0x8]
  a5a374: b9402be1     	ldr	w1, [sp, #0x28]
  a5a378: b9000001     	str	w1, [x0]
  a5a37c: b0007522     	adrp	x2, 0x18ff000 <_GLOBAL_OFFSET_TABLE_+0x2a98>
  a5a380: b9451842     	ldr	w2, [x2, #0x518]
  a5a384: b9401fe1     	ldr	w1, [sp, #0x1c]
  a5a388: 2a0103e0     	mov	w0, w1
  a5a38c: 531f7800     	lsl	w0, w0, #1
  a5a390: 0b010000     	add	w0, w0, w1
  a5a394: 531d7000     	lsl	w0, w0, #3
  a5a398: 93407c00     	sxtw	x0, w0
  a5a39c: 8b000040     	add	x0, x2, x0
  a5a3a0: b9400801     	ldr	w1, [x0, #0x8]
  a5a3a4: b94007e0     	ldr	w0, [sp, #0x4]
  a5a3a8: b9000001     	str	w1, [x0]
  a5a3ac: b0007522     	adrp	x2, 0x18ff000 <_GLOBAL_OFFSET_TABLE_+0x2a98>
  a5a3b0: b9451842     	ldr	w2, [x2, #0x518]
  a5a3b4: b9401fe1     	ldr	w1, [sp, #0x1c]
  a5a3b8: 2a0103e0     	mov	w0, w1
  a5a3bc: 531f7800     	lsl	w0, w0, #1
  a5a3c0: 0b010000     	add	w0, w0, w1
  a5a3c4: 531d7000     	lsl	w0, w0, #3
  a5a3c8: 11004000     	add	w0, w0, #0x10
  a5a3cc: 93407c00     	sxtw	x0, w0
  a5a3d0: b8606840     	ldr	w0, [x2, x0]
  a5a3d4: b90017e0     	str	w0, [sp, #0x14]
  a5a3d8: b0007522     	adrp	x2, 0x18ff000 <_GLOBAL_OFFSET_TABLE_+0x2a98>
  a5a3dc: b9451842     	ldr	w2, [x2, #0x518]
  a5a3e0: b9401fe1     	ldr	w1, [sp, #0x1c]
  a5a3e4: 2a0103e0     	mov	w0, w1
  a5a3e8: 531f7800     	lsl	w0, w0, #1
  a5a3ec: 0b010000     	add	w0, w0, w1
  a5a3f0: 531d7000     	lsl	w0, w0, #3
  a5a3f4: 93407c00     	sxtw	x0, w0
  a5a3f8: 8b000040     	add	x0, x2, x0
  a5a3fc: b9400c01     	ldr	w1, [x0, #0xc]
  a5a400: b94003e0     	ldr	w0, [sp]
  a5a404: b9000001     	str	w1, [x0]
  a5a408: b94017e0     	ldr	w0, [sp, #0x14]
  a5a40c: 1400000b     	b	0xa5a438 <BuiltIn_GetCommonMethod(char**, int*, int*, int*)+0x258>
  a5a410: b94023e0     	ldr	w0, [sp, #0x20]
  a5a414: 11006000     	add	w0, w0, #0x18
  a5a418: b90023e0     	str	w0, [sp, #0x20]
  a5a41c: b9401fe0     	ldr	w0, [sp, #0x1c]
  a5a420: 11000400     	add	w0, w0, #0x1
  a5a424: b9001fe0     	str	w0, [sp, #0x1c]
  a5a428: b94023e0     	ldr	w0, [sp, #0x20]
  a5a42c: 71239c1f     	cmp	w0, #0x8e7
  a5a430: 54ffee69     	b.ls	0xa5a1fc <BuiltIn_GetCommonMethod(char**, int*, int*, int*)+0x1c>
  a5a434: d2800000     	mov	x0, #0x0                // =0
  a5a438: 9100c3ff     	add	sp, sp, #0x30
  a5a43c: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

00a5c268 <GScr_SetLocalProfileVar()>:
  a5c268: a9be7bfd     	stp	x29, x30, [sp, #-0x20]!
  a5c26c: 910003fd     	mov	x29, sp
  a5c270: 52800001     	mov	w1, #0x0                // =0
  a5c274: 52800000     	mov	w0, #0x0                // =0
  a5c278: 97fb1610     	bl	0x921ab8 <Scr_GetConstString(int, unsigned int)>
  a5c27c: b90017e0     	str	w0, [sp, #0x14]
  a5c280: b94017e0     	ldr	w0, [sp, #0x14]
  a5c284: 7100001f     	cmp	w0, #0x0
  a5c288: 54000061     	b.ne	0xa5c294 <GScr_SetLocalProfileVar()+0x2c>
  a5c28c: b9001fff     	str	wzr, [sp, #0x1c]
  a5c290: 1400000d     	b	0xa5c2c4 <GScr_SetLocalProfileVar()+0x5c>
  a5c294: f0007520     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  a5c298: b945d800     	ldr	w0, [x0, #0x5d8]
  a5c29c: b9400002     	ldr	w2, [x0]
  a5c2a0: b94017e1     	ldr	w1, [sp, #0x14]
  a5c2a4: 2a0103e0     	mov	w0, w1
  a5c2a8: 531f7800     	lsl	w0, w0, #1
  a5c2ac: 0b010000     	add	w0, w0, w1
  a5c2b0: 531d7000     	lsl	w0, w0, #3
  a5c2b4: 11001000     	add	w0, w0, #0x4
  a5c2b8: 2a0203e1     	mov	w1, w2
  a5c2bc: 0b010000     	add	w0, w0, w1
  a5c2c0: b9001fe0     	str	w0, [sp, #0x1c]
  a5c2c4: b9401fe0     	ldr	w0, [sp, #0x1c]
  a5c2c8: 9401c4f9     	bl	0xacd6ac <GamerProfile_IsValidProfileVariable(char*)>
  a5c2cc: 39004fe0     	strb	w0, [sp, #0x13]
  a5c2d0: 39404fe0     	ldrb	w0, [sp, #0x13]
  a5c2d4: 52000000     	eor	w0, w0, #0x1
  a5c2d8: 12001c00     	and	w0, w0, #0xff
  a5c2dc: 12000000     	and	w0, w0, #0x1
  a5c2e0: 7100001f     	cmp	w0, #0x0
  a5c2e4: 540001e0     	b.eq	0xa5c320 <GScr_SetLocalProfileVar()+0xb8>
  a5c2e8: b9401fe1     	ldr	w1, [sp, #0x1c]
  a5c2ec: b0003ca0     	adrp	x0, 0x11f1000 <NAN+0xfc0>
  a5c2f0: 113ac000     	add	w0, w0, #0xeb0
  a5c2f4: 941226bd     	bl	0xee5de8 <va(char*, ...)>
  a5c2f8: b9001fe0     	str	w0, [sp, #0x1c]
  a5c2fc: b9401fe1     	ldr	w1, [sp, #0x1c]
  a5c300: 52800000     	mov	w0, #0x0                // =0
  a5c304: 97e9fbb0     	bl	0x4db1c4 <Scr_SetErrorMessage(int, char*)>
  a5c308: b0007540     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a5c30c: b94c0c00     	ldr	w0, [x0, #0xc0c]
  a5c310: 3900581f     	strb	wzr, [x0, #0x16]
  a5c314: 52800000     	mov	w0, #0x0                // =0
  a5c318: 97e9c736     	bl	0x4cdff0 <Scr_ErrorInternal(int)>
  a5c31c: 1400003f     	b	0xa5c418 <GScr_SetLocalProfileVar()+0x1b0>
  a5c320: 52800021     	mov	w1, #0x1                // =1
  a5c324: 52800000     	mov	w0, #0x0                // =0
  a5c328: 97fb15e4     	bl	0x921ab8 <Scr_GetConstString(int, unsigned int)>
  a5c32c: b90017e0     	str	w0, [sp, #0x14]
  a5c330: b94017e0     	ldr	w0, [sp, #0x14]
  a5c334: 7100001f     	cmp	w0, #0x0
  a5c338: 54000061     	b.ne	0xa5c344 <GScr_SetLocalProfileVar()+0xdc>
  a5c33c: b9001bff     	str	wzr, [sp, #0x18]
  a5c340: 1400000d     	b	0xa5c374 <GScr_SetLocalProfileVar()+0x10c>
  a5c344: f0007520     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  a5c348: b945d800     	ldr	w0, [x0, #0x5d8]
  a5c34c: b9400002     	ldr	w2, [x0]
  a5c350: b94017e1     	ldr	w1, [sp, #0x14]
  a5c354: 2a0103e0     	mov	w0, w1
  a5c358: 531f7800     	lsl	w0, w0, #1
  a5c35c: 0b010000     	add	w0, w0, w1
  a5c360: 531d7000     	lsl	w0, w0, #3
  a5c364: 11001000     	add	w0, w0, #0x4
  a5c368: 2a0203e1     	mov	w1, w2
  a5c36c: 0b010000     	add	w0, w0, w1
  a5c370: b9001be0     	str	w0, [sp, #0x18]
  a5c374: f0007520     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  a5c378: b94b8800     	ldr	w0, [x0, #0xb88]
  a5c37c: b9400001     	ldr	w1, [x0]
  a5c380: f0007522     	adrp	x2, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  a5c384: b94c3c42     	ldr	w2, [x2, #0xc3c]
  a5c388: 2a0103e0     	mov	w0, w1
  a5c38c: 531f7800     	lsl	w0, w0, #1
  a5c390: 0b010000     	add	w0, w0, w1
  a5c394: 531d7000     	lsl	w0, w0, #3
  a5c398: 93407c00     	sxtw	x0, w0
  a5c39c: 8b000040     	add	x0, x2, x0
  a5c3a0: b9400401     	ldr	w1, [x0, #0x4]
  a5c3a4: f0007520     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  a5c3a8: b94b8800     	ldr	w0, [x0, #0xb88]
  a5c3ac: b9400000     	ldr	w0, [x0]
  a5c3b0: 6b00003f     	cmp	w1, w0
  a5c3b4: 540000e0     	b.eq	0xa5c3d0 <GScr_SetLocalProfileVar()+0x168>
  a5c3b8: b9401be3     	ldr	w3, [sp, #0x18]
  a5c3bc: 12800002     	mov	w2, #-0x1               // =-1
  a5c3c0: 12800001     	mov	w1, #-0x1               // =-1
  a5c3c4: b9401fe0     	ldr	w0, [sp, #0x1c]
  a5c3c8: 97f3c510     	bl	0x74d808 <GamerProfile_SetVariableFromString_Internal(char*, unsigned int, int, char*)>
  a5c3cc: 14000013     	b	0xa5c418 <GScr_SetLocalProfileVar()+0x1b0>
  a5c3d0: f0007520     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  a5c3d4: b94b8800     	ldr	w0, [x0, #0xb88]
  a5c3d8: b9400001     	ldr	w1, [x0]
  a5c3dc: f0007522     	adrp	x2, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  a5c3e0: b94c3c42     	ldr	w2, [x2, #0xc3c]
  a5c3e4: 2a0103e0     	mov	w0, w1
  a5c3e8: 531f7800     	lsl	w0, w0, #1
  a5c3ec: 0b010000     	add	w0, w0, w1
  a5c3f0: 531d7000     	lsl	w0, w0, #3
  a5c3f4: 93407c00     	sxtw	x0, w0
  a5c3f8: 8b000040     	add	x0, x2, x0
  a5c3fc: b9400800     	ldr	w0, [x0, #0x8]
  a5c400: b9401be3     	ldr	w3, [sp, #0x18]
  a5c404: 12800002     	mov	w2, #-0x1               // =-1
  a5c408: 2a0003e1     	mov	w1, w0
  a5c40c: b9401fe0     	ldr	w0, [sp, #0x1c]
  a5c410: 97f3c4fe     	bl	0x74d808 <GamerProfile_SetVariableFromString_Internal(char*, unsigned int, int, char*)>
  a5c414: d503201f     	nop
  a5c418: a8c27bfd     	ldp	x29, x30, [sp], #0x20
  a5c41c: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

00ac1e10 <ScriptVehicle_GetMethod(char**, int*, int*)>:
  ac1e10: d100c3ff     	sub	sp, sp, #0x30
  ac1e14: b9000fe0     	str	w0, [sp, #0xc]
  ac1e18: b9000be1     	str	w1, [sp, #0x8]
  ac1e1c: b90007e2     	str	w2, [sp, #0x4]
  ac1e20: b9001fff     	str	wzr, [sp, #0x1c]
  ac1e24: b90023ff     	str	wzr, [sp, #0x20]
  ac1e28: b0007221     	adrp	x1, 0x1906000 <_GLOBAL_OFFSET_TABLE_+0x9a98>
  ac1e2c: b9498821     	ldr	w1, [x1, #0x988]
  ac1e30: b94023e0     	ldr	w0, [sp, #0x20]
  ac1e34: 0b000020     	add	w0, w1, w0
  ac1e38: 2a0003e0     	mov	w0, w0
  ac1e3c: b9400000     	ldr	w0, [x0]
  ac1e40: b90027e0     	str	w0, [sp, #0x24]
  ac1e44: b9400fe0     	ldr	w0, [sp, #0xc]
  ac1e48: b9400000     	ldr	w0, [x0]
  ac1e4c: b9002fe0     	str	w0, [sp, #0x2c]
  ac1e50: b9402fe0     	ldr	w0, [sp, #0x2c]
  ac1e54: 39400000     	ldrb	w0, [x0]
  ac1e58: 39006be0     	strb	w0, [sp, #0x1a]
  ac1e5c: b94027e0     	ldr	w0, [sp, #0x24]
  ac1e60: 39400000     	ldrb	w0, [x0]
  ac1e64: 39406be1     	ldrb	w1, [sp, #0x1a]
  ac1e68: 6b00003f     	cmp	w1, w0
  ac1e6c: 1a9f27e0     	cset	w0, lo
  ac1e70: 39006fe0     	strb	w0, [sp, #0x1b]
  ac1e74: b94027e0     	ldr	w0, [sp, #0x24]
  ac1e78: 39400000     	ldrb	w0, [x0]
  ac1e7c: 39406be1     	ldrb	w1, [sp, #0x1a]
  ac1e80: 6b00003f     	cmp	w1, w0
  ac1e84: 54000160     	b.eq	0xac1eb0 <ScriptVehicle_GetMethod(char**, int*, int*)+0xa0>
  ac1e88: d503201f     	nop
  ac1e8c: 14000002     	b	0xac1e94 <ScriptVehicle_GetMethod(char**, int*, int*)+0x84>
  ac1e90: d503201f     	nop
  ac1e94: 39406fe1     	ldrb	w1, [sp, #0x1b]
  ac1e98: 39406fe0     	ldrb	w0, [sp, #0x1b]
  ac1e9c: 0b000020     	add	w0, w1, w0
  ac1ea0: 52800021     	mov	w1, #0x1                // =1
  ac1ea4: 4b000020     	sub	w0, w1, w0
  ac1ea8: b9002be0     	str	w0, [sp, #0x28]
  ac1eac: 14000022     	b	0xac1f34 <ScriptVehicle_GetMethod(char**, int*, int*)+0x124>
  ac1eb0: 39406be0     	ldrb	w0, [sp, #0x1a]
  ac1eb4: 7100001f     	cmp	w0, #0x0
  ac1eb8: 540003a0     	b.eq	0xac1f2c <ScriptVehicle_GetMethod(char**, int*, int*)+0x11c>
  ac1ebc: b9402fe0     	ldr	w0, [sp, #0x2c]
  ac1ec0: 39400400     	ldrb	w0, [x0, #0x1]
  ac1ec4: 39006be0     	strb	w0, [sp, #0x1a]
  ac1ec8: b94027e0     	ldr	w0, [sp, #0x24]
  ac1ecc: 11000400     	add	w0, w0, #0x1
  ac1ed0: 2a0003e0     	mov	w0, w0
  ac1ed4: 39400000     	ldrb	w0, [x0]
  ac1ed8: 39406be1     	ldrb	w1, [sp, #0x1a]
  ac1edc: 6b00003f     	cmp	w1, w0
  ac1ee0: 1a9f27e0     	cset	w0, lo
  ac1ee4: 39006fe0     	strb	w0, [sp, #0x1b]
  ac1ee8: b94027e0     	ldr	w0, [sp, #0x24]
  ac1eec: 11000400     	add	w0, w0, #0x1
  ac1ef0: 2a0003e0     	mov	w0, w0
  ac1ef4: 39400000     	ldrb	w0, [x0]
  ac1ef8: 39406be1     	ldrb	w1, [sp, #0x1a]
  ac1efc: 6b00003f     	cmp	w1, w0
  ac1f00: 54fffc81     	b.ne	0xac1e90 <ScriptVehicle_GetMethod(char**, int*, int*)+0x80>
  ac1f04: b9402fe0     	ldr	w0, [sp, #0x2c]
  ac1f08: 11000800     	add	w0, w0, #0x2
  ac1f0c: b9002fe0     	str	w0, [sp, #0x2c]
  ac1f10: b94027e0     	ldr	w0, [sp, #0x24]
  ac1f14: 11000800     	add	w0, w0, #0x2
  ac1f18: b90027e0     	str	w0, [sp, #0x24]
  ac1f1c: 39406be0     	ldrb	w0, [sp, #0x1a]
  ac1f20: 7100001f     	cmp	w0, #0x0
  ac1f24: 54fff961     	b.ne	0xac1e50 <ScriptVehicle_GetMethod(char**, int*, int*)+0x40>
  ac1f28: 14000002     	b	0xac1f30 <ScriptVehicle_GetMethod(char**, int*, int*)+0x120>
  ac1f2c: d503201f     	nop
  ac1f30: b9002bff     	str	wzr, [sp, #0x28]
  ac1f34: b9402be0     	ldr	w0, [sp, #0x28]
  ac1f38: 7100001f     	cmp	w0, #0x0
  ac1f3c: 54000661     	b.ne	0xac2008 <ScriptVehicle_GetMethod(char**, int*, int*)+0x1f8>
  ac1f40: b0007222     	adrp	x2, 0x1906000 <_GLOBAL_OFFSET_TABLE_+0x9a98>
  ac1f44: b9498842     	ldr	w2, [x2, #0x988]
  ac1f48: b9401fe1     	ldr	w1, [sp, #0x1c]
  ac1f4c: 2a0103e0     	mov	w0, w1
  ac1f50: 531f7800     	lsl	w0, w0, #1
  ac1f54: 0b010000     	add	w0, w0, w1
  ac1f58: 531d7000     	lsl	w0, w0, #3
  ac1f5c: 93407c00     	sxtw	x0, w0
  ac1f60: 8b000040     	add	x0, x2, x0
  ac1f64: b9400800     	ldr	w0, [x0, #0x8]
  ac1f68: b9002be0     	str	w0, [sp, #0x28]
  ac1f6c: b0007222     	adrp	x2, 0x1906000 <_GLOBAL_OFFSET_TABLE_+0x9a98>
  ac1f70: b9498842     	ldr	w2, [x2, #0x988]
  ac1f74: b9401fe1     	ldr	w1, [sp, #0x1c]
  ac1f78: 2a0103e0     	mov	w0, w1
  ac1f7c: 531f7800     	lsl	w0, w0, #1
  ac1f80: 0b010000     	add	w0, w0, w1
  ac1f84: 531d7000     	lsl	w0, w0, #3
  ac1f88: 93407c00     	sxtw	x0, w0
  ac1f8c: b8606841     	ldr	w1, [x2, x0]
  ac1f90: b9400fe0     	ldr	w0, [sp, #0xc]
  ac1f94: b9000001     	str	w1, [x0]
  ac1f98: b9400be0     	ldr	w0, [sp, #0x8]
  ac1f9c: b9402be1     	ldr	w1, [sp, #0x28]
  ac1fa0: b9000001     	str	w1, [x0]
  ac1fa4: b0007222     	adrp	x2, 0x1906000 <_GLOBAL_OFFSET_TABLE_+0x9a98>
  ac1fa8: b9498842     	ldr	w2, [x2, #0x988]
  ac1fac: b9401fe1     	ldr	w1, [sp, #0x1c]
  ac1fb0: 2a0103e0     	mov	w0, w1
  ac1fb4: 531f7800     	lsl	w0, w0, #1
  ac1fb8: 0b010000     	add	w0, w0, w1
  ac1fbc: 531d7000     	lsl	w0, w0, #3
  ac1fc0: 11004000     	add	w0, w0, #0x10
  ac1fc4: 93407c00     	sxtw	x0, w0
  ac1fc8: b8606840     	ldr	w0, [x2, x0]
  ac1fcc: b90017e0     	str	w0, [sp, #0x14]
  ac1fd0: b0007222     	adrp	x2, 0x1906000 <_GLOBAL_OFFSET_TABLE_+0x9a98>
  ac1fd4: b9498842     	ldr	w2, [x2, #0x988]
  ac1fd8: b9401fe1     	ldr	w1, [sp, #0x1c]
  ac1fdc: 2a0103e0     	mov	w0, w1
  ac1fe0: 531f7800     	lsl	w0, w0, #1
  ac1fe4: 0b010000     	add	w0, w0, w1
  ac1fe8: 531d7000     	lsl	w0, w0, #3
  ac1fec: 93407c00     	sxtw	x0, w0
  ac1ff0: 8b000040     	add	x0, x2, x0
  ac1ff4: b9400c01     	ldr	w1, [x0, #0xc]
  ac1ff8: b94007e0     	ldr	w0, [sp, #0x4]
  ac1ffc: b9000001     	str	w1, [x0]
  ac2000: b94017e0     	ldr	w0, [sp, #0x14]
  ac2004: 1400000b     	b	0xac2030 <ScriptVehicle_GetMethod(char**, int*, int*)+0x220>
  ac2008: b94023e0     	ldr	w0, [sp, #0x20]
  ac200c: 11006000     	add	w0, w0, #0x18
  ac2010: b90023e0     	str	w0, [sp, #0x20]
  ac2014: b9401fe0     	ldr	w0, [sp, #0x1c]
  ac2018: 11000400     	add	w0, w0, #0x1
  ac201c: b9001fe0     	str	w0, [sp, #0x1c]
  ac2020: b94023e0     	ldr	w0, [sp, #0x20]
  ac2024: 712abc1f     	cmp	w0, #0xaaf
  ac2028: 54fff009     	b.ls	0xac1e28 <ScriptVehicle_GetMethod(char**, int*, int*)+0x18>
  ac202c: d2800000     	mov	x0, #0x0                // =0
  ac2030: 9100c3ff     	add	sp, sp, #0x30
  ac2034: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

0091c9f0 <Scr_GetVariableFieldIndex(int, unsigned int, unsigned int)>:
  91c9f0: a9bd7bfd     	stp	x29, x30, [sp, #-0x30]!
  91c9f4: 910003fd     	mov	x29, sp
  91c9f8: b9001fe0     	str	w0, [sp, #0x1c]
  91c9fc: b9001be1     	str	w1, [sp, #0x18]
  91ca00: b90017e2     	str	w2, [sp, #0x14]
  91ca04: f0007f01     	adrp	x1, 0x18ff000 <_GLOBAL_OFFSET_TABLE_+0x2a98>
  91ca08: b946f421     	ldr	w1, [x1, #0x6f4]
  91ca0c: b9401fe0     	ldr	w0, [sp, #0x1c]
  91ca10: 53175800     	lsl	w0, w0, #9
  91ca14: 93407c00     	sxtw	x0, w0
  91ca18: b8606821     	ldr	w1, [x1, x0]
  91ca1c: b9401be0     	ldr	w0, [sp, #0x18]
  91ca20: 531d7000     	lsl	w0, w0, #3
  91ca24: 0b010000     	add	w0, w0, w1
  91ca28: 2a0003e0     	mov	w0, w0
  91ca2c: b9400400     	ldr	w0, [x0, #0x4]
  91ca30: b9002fe0     	str	w0, [sp, #0x2c]
  91ca34: b9402fe0     	ldr	w0, [sp, #0x2c]
  91ca38: 12001800     	and	w0, w0, #0x7f
  91ca3c: b9002be0     	str	w0, [sp, #0x28]
  91ca40: b9402be0     	ldr	w0, [sp, #0x28]
  91ca44: 7100481f     	cmp	w0, #0x12
  91ca48: 54000108     	b.hi	0x91ca68 <Scr_GetVariableFieldIndex(int, unsigned int, unsigned int)+0x78>
  91ca4c: b94017e2     	ldr	w2, [sp, #0x14]
  91ca50: b9401be1     	ldr	w1, [sp, #0x18]
  91ca54: b9401fe0     	ldr	w0, [sp, #0x1c]
  91ca58: 97ffe725     	bl	0x9166ec <GetVariable(int, unsigned int, unsigned int)>
  91ca5c: 790047e0     	strh	w0, [sp, #0x22]
  91ca60: 794047e0     	ldrh	w0, [sp, #0x22]
  91ca64: 14000048     	b	0x91cb84 <Scr_GetVariableFieldIndex(int, unsigned int, unsigned int)+0x194>
  91ca68: b9402be0     	ldr	w0, [sp, #0x28]
  91ca6c: 7100501f     	cmp	w0, #0x14
  91ca70: 54000380     	b.eq	0x91cae0 <Scr_GetVariableFieldIndex(int, unsigned int, unsigned int)+0xf0>
  91ca74: f0007f21     	adrp	x1, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  91ca78: b9437421     	ldr	w1, [x1, #0x374]
  91ca7c: b9402be0     	ldr	w0, [sp, #0x28]
  91ca80: 531e7400     	lsl	w0, w0, #2
  91ca84: 93407c00     	sxtw	x0, w0
  91ca88: b8606820     	ldr	w0, [x1, x0]
  91ca8c: 2a0003e1     	mov	w1, w0
  91ca90: f00045e0     	adrp	x0, 0x11db000 <NAN+0x70>
  91ca94: 11184000     	add	w0, w0, #0x610
  91ca98: 941724d4     	bl	0xee5de8 <va(char*, ...)>
  91ca9c: b90027e0     	str	w0, [sp, #0x24]
  91caa0: b94027e1     	ldr	w1, [sp, #0x24]
  91caa4: b9401fe0     	ldr	w0, [sp, #0x1c]
  91caa8: 97eef9c7     	bl	0x4db1c4 <Scr_SetErrorMessage(int, char*)>
  91caac: b0007f41     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  91cab0: b94c0c21     	ldr	w1, [x1, #0xc0c]
  91cab4: b9401fe2     	ldr	w2, [sp, #0x1c]
  91cab8: 52885500     	mov	w0, #0x42a8             // =17064
  91cabc: 1b007c40     	mul	w0, w2, w0
  91cac0: 11004000     	add	w0, w0, #0x10
  91cac4: 93407c00     	sxtw	x0, w0
  91cac8: 8b000020     	add	x0, x1, x0
  91cacc: 3900181f     	strb	wzr, [x0, #0x6]
  91cad0: b9401fe0     	ldr	w0, [sp, #0x1c]
  91cad4: 97eec547     	bl	0x4cdff0 <Scr_ErrorInternal(int)>
  91cad8: 52800000     	mov	w0, #0x0                // =0
  91cadc: 1400002a     	b	0x91cb84 <Scr_GetVariableFieldIndex(int, unsigned int, unsigned int)+0x194>
  91cae0: b9402fe0     	ldr	w0, [sp, #0x2c]
  91cae4: 12190000     	and	w0, w0, #0x80
  91cae8: 7100001f     	cmp	w0, #0x0
  91caec: 54000160     	b.eq	0x91cb18 <Scr_GetVariableFieldIndex(int, unsigned int, unsigned int)+0x128>
  91caf0: b94017e2     	ldr	w2, [sp, #0x14]
  91caf4: b9401be1     	ldr	w1, [sp, #0x18]
  91caf8: b9401fe0     	ldr	w0, [sp, #0x1c]
  91cafc: 97ffe5ff     	bl	0x9162f8 <FindVariable(int, unsigned int, unsigned int)>
  91cb00: b9002fe0     	str	w0, [sp, #0x2c]
  91cb04: b9402fe0     	ldr	w0, [sp, #0x2c]
  91cb08: 7100001f     	cmp	w0, #0x0
  91cb0c: 54000060     	b.eq	0x91cb18 <Scr_GetVariableFieldIndex(int, unsigned int, unsigned int)+0x128>
  91cb10: 52800020     	mov	w0, #0x1                // =1
  91cb14: 14000002     	b	0x91cb1c <Scr_GetVariableFieldIndex(int, unsigned int, unsigned int)+0x12c>
  91cb18: 52800000     	mov	w0, #0x0                // =0
  91cb1c: 12000000     	and	w0, w0, #0x1
  91cb20: 7100001f     	cmp	w0, #0x0
  91cb24: 54000060     	b.eq	0x91cb30 <Scr_GetVariableFieldIndex(int, unsigned int, unsigned int)+0x140>
  91cb28: b9402fe0     	ldr	w0, [sp, #0x2c]
  91cb2c: 14000016     	b	0x91cb84 <Scr_GetVariableFieldIndex(int, unsigned int, unsigned int)+0x194>
  91cb30: d0007f01     	adrp	x1, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  91cb34: b9478c21     	ldr	w1, [x1, #0x78c]
  91cb38: b9401fe2     	ldr	w2, [sp, #0x1c]
  91cb3c: 52800a80     	mov	w0, #0x54               // =84
  91cb40: 1b007c40     	mul	w0, w2, w0
  91cb44: 1100c000     	add	w0, w0, #0x30
  91cb48: 93407c00     	sxtw	x0, w0
  91cb4c: 8b000020     	add	x0, x1, x0
  91cb50: b9401be1     	ldr	w1, [sp, #0x18]
  91cb54: b9000801     	str	w1, [x0, #0x8]
  91cb58: d0007f01     	adrp	x1, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  91cb5c: b9478c21     	ldr	w1, [x1, #0x78c]
  91cb60: b9401fe2     	ldr	w2, [sp, #0x1c]
  91cb64: 52800a80     	mov	w0, #0x54               // =84
  91cb68: 1b007c40     	mul	w0, w2, w0
  91cb6c: 1100c000     	add	w0, w0, #0x30
  91cb70: 93407c00     	sxtw	x0, w0
  91cb74: 8b000020     	add	x0, x1, x0
  91cb78: b94017e1     	ldr	w1, [sp, #0x14]
  91cb7c: b9000c01     	str	w1, [x0, #0xc]
  91cb80: 52800000     	mov	w0, #0x0                // =0
  91cb84: a8c37bfd     	ldp	x29, x30, [sp], #0x30
  91cb88: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

002dc2b8 <BG_GetViewmodelWeaponIndex(playerState_s*)>:
  2dc2b8: a9bd7bfd     	stp	x29, x30, [sp, #-0x30]!
  2dc2bc: 910003fd     	mov	x29, sp
  2dc2c0: b9001fe0     	str	w0, [sp, #0x1c]
  2dc2c4: b9401fe0     	ldr	w0, [sp, #0x1c]
  2dc2c8: f9400800     	ldr	x0, [x0, #0x10]
  2dc2cc: 927f0000     	and	x0, x0, #0x2
  2dc2d0: f100001f     	cmp	x0, #0x0
  2dc2d4: 540001c0     	b.eq	0x2dc30c <BG_GetViewmodelWeaponIndex(playerState_s*)+0x54>
  2dc2d8: b9401fe0     	ldr	w0, [sp, #0x1c]
  2dc2dc: b941d000     	ldr	w0, [x0, #0x1d0]
  2dc2e0: 7100541f     	cmp	w0, #0x15
  2dc2e4: 5400014d     	b.le	0x2dc30c <BG_GetViewmodelWeaponIndex(playerState_s*)+0x54>
  2dc2e8: b9401fe0     	ldr	w0, [sp, #0x1c]
  2dc2ec: b941d000     	ldr	w0, [x0, #0x1d0]
  2dc2f0: 7100741f     	cmp	w0, #0x1d
  2dc2f4: 540000cc     	b.gt	0x2dc30c <BG_GetViewmodelWeaponIndex(playerState_s*)+0x54>
  2dc2f8: b9401fe0     	ldr	w0, [sp, #0x1c]
  2dc2fc: 11069000     	add	w0, w0, #0x1a4
  2dc300: 2a0003e0     	mov	w0, w0
  2dc304: 97fed3da     	bl	0x29126c <Weapon ghidra_bitcast<Weapon, unsigned int>(unsigned int const&)>
  2dc308: 14000024     	b	0x2dc398 <BG_GetViewmodelWeaponIndex(playerState_s*)+0xe0>
  2dc30c: b9401fe0     	ldr	w0, [sp, #0x1c]
  2dc310: b941d000     	ldr	w0, [x0, #0x1d0]
  2dc314: b9002fe0     	str	w0, [sp, #0x2c]
  2dc318: b9402fe0     	ldr	w0, [sp, #0x2c]
  2dc31c: 71004c1f     	cmp	w0, #0x13
  2dc320: 540000e0     	b.eq	0x2dc33c <BG_GetViewmodelWeaponIndex(playerState_s*)+0x84>
  2dc324: b9402fe0     	ldr	w0, [sp, #0x2c]
  2dc328: 7100501f     	cmp	w0, #0x14
  2dc32c: 54000080     	b.eq	0x2dc33c <BG_GetViewmodelWeaponIndex(playerState_s*)+0x84>
  2dc330: b9402fe0     	ldr	w0, [sp, #0x2c]
  2dc334: 7100541f     	cmp	w0, #0x15
  2dc338: 54000261     	b.ne	0x2dc384 <BG_GetViewmodelWeaponIndex(playerState_s*)+0xcc>
  2dc33c: b9401fe0     	ldr	w0, [sp, #0x1c]
  2dc340: b941b800     	ldr	w0, [x0, #0x1b8]
  2dc344: 9400030b     	bl	0x2dcf70 <BG_IsUseAsMeleeWeapon(Weapon)>
  2dc348: 3900afe0     	strb	w0, [sp, #0x2b]
  2dc34c: 3940afe0     	ldrb	w0, [sp, #0x2b]
  2dc350: 52000000     	eor	w0, w0, #0x1
  2dc354: 12001c00     	and	w0, w0, #0xff
  2dc358: 12000000     	and	w0, w0, #0x1
  2dc35c: 7100001f     	cmp	w0, #0x0
  2dc360: 54000120     	b.eq	0x2dc384 <BG_GetViewmodelWeaponIndex(playerState_s*)+0xcc>
  2dc364: b9402fe0     	ldr	w0, [sp, #0x2c]
  2dc368: 7100541f     	cmp	w0, #0x15
  2dc36c: 540000c0     	b.eq	0x2dc384 <BG_GetViewmodelWeaponIndex(playerState_s*)+0xcc>
  2dc370: b9401fe0     	ldr	w0, [sp, #0x1c]
  2dc374: 11073000     	add	w0, w0, #0x1cc
  2dc378: 2a0003e0     	mov	w0, w0
  2dc37c: 97fed3bc     	bl	0x29126c <Weapon ghidra_bitcast<Weapon, unsigned int>(unsigned int const&)>
  2dc380: 14000006     	b	0x2dc398 <BG_GetViewmodelWeaponIndex(playerState_s*)+0xe0>
  2dc384: b9401fe0     	ldr	w0, [sp, #0x1c]
  2dc388: 1106e000     	add	w0, w0, #0x1b8
  2dc38c: 2a0003e0     	mov	w0, w0
  2dc390: 97fed3b7     	bl	0x29126c <Weapon ghidra_bitcast<Weapon, unsigned int>(unsigned int const&)>
  2dc394: d503201f     	nop
  2dc398: a8c37bfd     	ldp	x29, x30, [sp], #0x30
  2dc39c: d65f03c0     	ret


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

007856f8 <GScr_GetLocalProfileString()>:
  7856f8: a9be7bfd     	stp	x29, x30, [sp, #-0x20]!
  7856fc: 910003fd     	mov	x29, sp
  785700: d0008be0     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  785704: b94b8800     	ldr	w0, [x0, #0xb88]
  785708: b9400001     	ldr	w1, [x0]
  78570c: d0008be2     	adrp	x2, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  785710: b94c3c42     	ldr	w2, [x2, #0xc3c]
  785714: 2a0103e0     	mov	w0, w1
  785718: 531f7800     	lsl	w0, w0, #1
  78571c: 0b010000     	add	w0, w0, w1
  785720: 531d7000     	lsl	w0, w0, #3
  785724: 93407c00     	sxtw	x0, w0
  785728: 8b000040     	add	x0, x2, x0
  78572c: b9400401     	ldr	w1, [x0, #0x4]
  785730: d0008be0     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  785734: b94b8800     	ldr	w0, [x0, #0xb88]
  785738: b9400000     	ldr	w0, [x0]
  78573c: 6b00003f     	cmp	w1, w0
  785740: 540001e1     	b.ne	0x78577c <GScr_GetLocalProfileString()+0x84>
  785744: d0008be0     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  785748: b94b8800     	ldr	w0, [x0, #0xb88]
  78574c: b9400001     	ldr	w1, [x0]
  785750: d0008be2     	adrp	x2, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  785754: b94c3c42     	ldr	w2, [x2, #0xc3c]
  785758: 2a0103e0     	mov	w0, w1
  78575c: 531f7800     	lsl	w0, w0, #1
  785760: 0b010000     	add	w0, w0, w1
  785764: 531d7000     	lsl	w0, w0, #3
  785768: 93407c00     	sxtw	x0, w0
  78576c: 8b000040     	add	x0, x2, x0
  785770: b9400800     	ldr	w0, [x0, #0x8]
  785774: b9001be0     	str	w0, [sp, #0x18]
  785778: 14000003     	b	0x785784 <GScr_GetLocalProfileString()+0x8c>
  78577c: 12800000     	mov	w0, #-0x1               // =-1
  785780: b9001be0     	str	w0, [sp, #0x18]
  785784: 52800001     	mov	w1, #0x0                // =0
  785788: 52800000     	mov	w0, #0x0                // =0
  78578c: 940670cb     	bl	0x921ab8 <Scr_GetConstString(int, unsigned int)>
  785790: b90017e0     	str	w0, [sp, #0x14]
  785794: b94017e0     	ldr	w0, [sp, #0x14]
  785798: 7100001f     	cmp	w0, #0x0
  78579c: 54000061     	b.ne	0x7857a8 <GScr_GetLocalProfileString()+0xb0>
  7857a0: b9001fff     	str	wzr, [sp, #0x1c]
  7857a4: 1400000d     	b	0x7857d8 <GScr_GetLocalProfileString()+0xe0>
  7857a8: d0008be0     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  7857ac: b945d800     	ldr	w0, [x0, #0x5d8]
  7857b0: b9400002     	ldr	w2, [x0]
  7857b4: b94017e1     	ldr	w1, [sp, #0x14]
  7857b8: 2a0103e0     	mov	w0, w1
  7857bc: 531f7800     	lsl	w0, w0, #1
  7857c0: 0b010000     	add	w0, w0, w1
  7857c4: 531d7000     	lsl	w0, w0, #3
  7857c8: 11001000     	add	w0, w0, #0x4
  7857cc: 2a0203e1     	mov	w1, w2
  7857d0: 0b010000     	add	w0, w0, w1
  7857d4: b9001fe0     	str	w0, [sp, #0x1c]
  7857d8: b9401be1     	ldr	w1, [sp, #0x18]
  7857dc: b9401fe0     	ldr	w0, [sp, #0x1c]
  7857e0: 940d1d05     	bl	0xaccbf4 <GamerProfile_GetString(char*, unsigned int)>
  7857e4: b9001fe0     	str	w0, [sp, #0x1c]
  7857e8: b9401fe1     	ldr	w1, [sp, #0x1c]
  7857ec: 52800000     	mov	w0, #0x0                // =0
  7857f0: 94066843     	bl	0x91f8fc <Scr_AddString(int, char*)>
  7857f4: d503201f     	nop
  7857f8: a8c27bfd     	ldp	x29, x30, [sp], #0x20
  7857fc: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

00870d64 <PlayerCmd_GetWeaponAmmoClip(scr_entref_t)>:
  870d64: a9bc7bfd     	stp	x29, x30, [sp, #-0x40]!
  870d68: 910003fd     	mov	x29, sp
  870d6c: f9000fe0     	str	x0, [sp, #0x18]
  870d70: 910063e0     	add	x0, sp, #0x18
  870d74: 2a0003e0     	mov	w0, w0
  870d78: b9400000     	ldr	w0, [x0]
  870d7c: 53107c00     	lsr	w0, w0, #16
  870d80: 7100001f     	cmp	w0, #0x0
  870d84: 54000541     	b.ne	0x870e2c <PlayerCmd_GetWeaponAmmoClip(scr_entref_t)+0xc8>
  870d88: 910063e0     	add	x0, sp, #0x18
  870d8c: 2a0003e0     	mov	w0, w0
  870d90: b9400000     	ldr	w0, [x0]
  870d94: 12003c00     	and	w0, w0, #0xffff
  870d98: b9002fe0     	str	w0, [sp, #0x2c]
  870d9c: b9402fe1     	ldr	w1, [sp, #0x2c]
  870da0: 52806380     	mov	w0, #0x31c              // =796
  870da4: 1b007c21     	mul	w1, w1, w0
  870da8: f0008480     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  870dac: b947d400     	ldr	w0, [x0, #0x7d4]
  870db0: 0b000020     	add	w0, w1, w0
  870db4: b90033e0     	str	w0, [sp, #0x30]
  870db8: f0008481     	adrp	x1, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  870dbc: b947d421     	ldr	w1, [x1, #0x7d4]
  870dc0: b9402fe2     	ldr	w2, [sp, #0x2c]
  870dc4: 52806380     	mov	w0, #0x31c              // =796
  870dc8: 1b007c40     	mul	w0, w2, w0
  870dcc: 11054000     	add	w0, w0, #0x150
  870dd0: 93407c00     	sxtw	x0, w0
  870dd4: 8b000020     	add	x0, x1, x0
  870dd8: b9400400     	ldr	w0, [x0, #0x4]
  870ddc: f100001f     	cmp	x0, #0x0
  870de0: 54000421     	b.ne	0x870e64 <PlayerCmd_GetWeaponAmmoClip(scr_entref_t)+0x100>
  870de4: b9402fe1     	ldr	w1, [sp, #0x2c]
  870de8: b0004b00     	adrp	x0, 0x11d1000 <NAN+0x138>
  870dec: 113f6000     	add	w0, w0, #0xfd8
  870df0: 9419d3fe     	bl	0xee5de8 <va(char*, ...)>
  870df4: b9003fe0     	str	w0, [sp, #0x3c]
  870df8: d0008460     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  870dfc: b9478c00     	ldr	w0, [x0, #0x78c]
  870e00: 12800001     	mov	w1, #-0x1               // =-1
  870e04: b9000c01     	str	w1, [x0, #0xc]
  870e08: b9403fe1     	ldr	w1, [sp, #0x3c]
  870e0c: 52800000     	mov	w0, #0x0                // =0
  870e10: 97f1a8ed     	bl	0x4db1c4 <Scr_SetErrorMessage(int, char*)>
  870e14: b00084a0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  870e18: b94c0c00     	ldr	w0, [x0, #0xc0c]
  870e1c: 3900581f     	strb	wzr, [x0, #0x16]
  870e20: 52800000     	mov	w0, #0x0                // =0
  870e24: 97f17473     	bl	0x4cdff0 <Scr_ErrorInternal(int)>
  870e28: 1400000f     	b	0x870e64 <PlayerCmd_GetWeaponAmmoClip(scr_entref_t)+0x100>
  870e2c: d0008460     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  870e30: b9478c00     	ldr	w0, [x0, #0x78c]
  870e34: 12800001     	mov	w1, #-0x1               // =-1
  870e38: b9000c01     	str	w1, [x0, #0xc]
  870e3c: b0004b00     	adrp	x0, 0x11d1000 <NAN+0x138>
  870e40: 113fe001     	add	w1, w0, #0xff8
  870e44: 52800000     	mov	w0, #0x0                // =0
  870e48: 97f1a8df     	bl	0x4db1c4 <Scr_SetErrorMessage(int, char*)>
  870e4c: b00084a0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  870e50: b94c0c00     	ldr	w0, [x0, #0xc0c]
  870e54: 3900581f     	strb	wzr, [x0, #0x16]
  870e58: 52800000     	mov	w0, #0x0                // =0
  870e5c: 97f17465     	bl	0x4cdff0 <Scr_ErrorInternal(int)>
  870e60: b90033ff     	str	wzr, [sp, #0x30]
  870e64: 52800001     	mov	w1, #0x0                // =0
  870e68: 52800000     	mov	w0, #0x0                // =0
  870e6c: 9402c313     	bl	0x921ab8 <Scr_GetConstString(int, unsigned int)>
  870e70: b9002fe0     	str	w0, [sp, #0x2c]
  870e74: b9402fe0     	ldr	w0, [sp, #0x2c]
  870e78: 7100001f     	cmp	w0, #0x0
  870e7c: 54000061     	b.ne	0x870e88 <PlayerCmd_GetWeaponAmmoClip(scr_entref_t)+0x124>
  870e80: b9003fff     	str	wzr, [sp, #0x3c]
  870e84: 1400000d     	b	0x870eb8 <PlayerCmd_GetWeaponAmmoClip(scr_entref_t)+0x154>
  870e88: f0008480     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  870e8c: b945d800     	ldr	w0, [x0, #0x5d8]
  870e90: b9400002     	ldr	w2, [x0]
  870e94: b9402fe1     	ldr	w1, [sp, #0x2c]
  870e98: 2a0103e0     	mov	w0, w1
  870e9c: 531f7800     	lsl	w0, w0, #1
  870ea0: 0b010000     	add	w0, w0, w1
  870ea4: 531d7000     	lsl	w0, w0, #3
  870ea8: 11001000     	add	w0, w0, #0x4
  870eac: 2a0203e1     	mov	w1, w2
  870eb0: 0b010000     	add	w0, w0, w1
  870eb4: b9003fe0     	str	w0, [sp, #0x3c]
  870eb8: b0008481     	adrp	x1, 0x1901000 <_GLOBAL_OFFSET_TABLE_+0x4a98>
  870ebc: b94cd821     	ldr	w1, [x1, #0xcd8]
  870ec0: b9403fe0     	ldr	w0, [sp, #0x3c]
  870ec4: 97e9da3a     	bl	0x2e77ac <BG_GetWeaponForFullName(char*, Weapon (*)(char*))>
  870ec8: b90023e0     	str	w0, [sp, #0x20]
  870ecc: b94023e0     	ldr	w0, [sp, #0x20]
  870ed0: 7100001f     	cmp	w0, #0x0
  870ed4: 54000560     	b.eq	0x870f80 <PlayerCmd_GetWeaponAmmoClip(scr_entref_t)+0x21c>
  870ed8: 394083e0     	ldrb	w0, [sp, #0x20]
  870edc: 7100001f     	cmp	w0, #0x0
  870ee0: 54000500     	b.eq	0x870f80 <PlayerCmd_GetWeaponAmmoClip(scr_entref_t)+0x21c>
  870ee4: b94033e0     	ldr	w0, [sp, #0x30]
  870ee8: b9415400     	ldr	w0, [x0, #0x154]
  870eec: b9002be0     	str	w0, [sp, #0x28]
  870ef0: b94023e0     	ldr	w0, [sp, #0x20]
  870ef4: 97e9cda3     	bl	0x2e4580 <BG_GetWeaponForAmmoClip(Weapon)>
  870ef8: b90023e0     	str	w0, [sp, #0x20]
  870efc: b9402be0     	ldr	w0, [sp, #0x28]
  870f00: 11092000     	add	w0, w0, #0x248
  870f04: b90037e0     	str	w0, [sp, #0x34]
  870f08: b9003bff     	str	wzr, [sp, #0x38]
  870f0c: b94037e0     	ldr	w0, [sp, #0x34]
  870f10: b9400001     	ldr	w1, [x0]
  870f14: b94023e0     	ldr	w0, [sp, #0x20]
  870f18: 6b00003f     	cmp	w1, w0
  870f1c: 54000181     	b.ne	0x870f4c <PlayerCmd_GetWeaponAmmoClip(scr_entref_t)+0x1e8>
  870f20: b9402be1     	ldr	w1, [sp, #0x28]
  870f24: b9403be0     	ldr	w0, [sp, #0x38]
  870f28: 11042000     	add	w0, w0, #0x108
  870f2c: 531e7400     	lsl	w0, w0, #2
  870f30: 93407c00     	sxtw	x0, w0
  870f34: 8b000020     	add	x0, x1, x0
  870f38: b9400800     	ldr	w0, [x0, #0x8]
  870f3c: 2a0003e1     	mov	w1, w0
  870f40: 52800000     	mov	w0, #0x0                // =0
  870f44: 97e4dbf4     	bl	0x1a7f14 <void Scr_AddInt<scriptInstance_t__enumerators, int>(scriptInstance_t__enumerators, int)>
  870f48: 14000012     	b	0x870f90 <PlayerCmd_GetWeaponAmmoClip(scr_entref_t)+0x22c>
  870f4c: b9403be0     	ldr	w0, [sp, #0x38]
  870f50: 11000400     	add	w0, w0, #0x1
  870f54: b9003be0     	str	w0, [sp, #0x38]
  870f58: b94037e0     	ldr	w0, [sp, #0x34]
  870f5c: 11007000     	add	w0, w0, #0x1c
  870f60: b90037e0     	str	w0, [sp, #0x34]
  870f64: b9403be0     	ldr	w0, [sp, #0x38]
  870f68: 7100381f     	cmp	w0, #0xe
  870f6c: 54fffd0d     	b.le	0x870f0c <PlayerCmd_GetWeaponAmmoClip(scr_entref_t)+0x1a8>
  870f70: 52800001     	mov	w1, #0x0                // =0
  870f74: 52800000     	mov	w0, #0x0                // =0
  870f78: 97e4dbe7     	bl	0x1a7f14 <void Scr_AddInt<scriptInstance_t__enumerators, int>(scriptInstance_t__enumerators, int)>
  870f7c: 14000005     	b	0x870f90 <PlayerCmd_GetWeaponAmmoClip(scr_entref_t)+0x22c>
  870f80: 52800001     	mov	w1, #0x0                // =0
  870f84: 52800000     	mov	w0, #0x0                // =0
  870f88: 97e4dbe3     	bl	0x1a7f14 <void Scr_AddInt<scriptInstance_t__enumerators, int>(scriptInstance_t__enumerators, int)>
  870f8c: d503201f     	nop
  870f90: a8c47bfd     	ldp	x29, x30, [sp], #0x40
  870f94: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

00a167d4 <PlayerCmd_getCurrentOffhand(scr_entref_t)>:
  a167d4: d110c3ff     	sub	sp, sp, #0x430
  a167d8: a9007bfd     	stp	x29, x30, [sp]
  a167dc: 910003fd     	mov	x29, sp
  a167e0: f9000fe0     	str	x0, [sp, #0x18]
  a167e4: 910063e0     	add	x0, sp, #0x18
  a167e8: 2a0003e0     	mov	w0, w0
  a167ec: b9400000     	ldr	w0, [x0]
  a167f0: 53107c00     	lsr	w0, w0, #16
  a167f4: 7100001f     	cmp	w0, #0x0
  a167f8: 54000541     	b.ne	0xa168a0 <PlayerCmd_getCurrentOffhand(scr_entref_t)+0xcc>
  a167fc: 910063e0     	add	x0, sp, #0x18
  a16800: 2a0003e0     	mov	w0, w0
  a16804: b9400000     	ldr	w0, [x0]
  a16808: 12003c00     	and	w0, w0, #0xffff
  a1680c: b9042be0     	str	w0, [sp, #0x428]
  a16810: b9442be1     	ldr	w1, [sp, #0x428]
  a16814: 52806380     	mov	w0, #0x31c              // =796
  a16818: 1b007c21     	mul	w1, w1, w0
  a1681c: b0007760     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  a16820: b947d400     	ldr	w0, [x0, #0x7d4]
  a16824: 0b000020     	add	w0, w1, w0
  a16828: b9042fe0     	str	w0, [sp, #0x42c]
  a1682c: b0007761     	adrp	x1, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  a16830: b947d421     	ldr	w1, [x1, #0x7d4]
  a16834: b9442be2     	ldr	w2, [sp, #0x428]
  a16838: 52806380     	mov	w0, #0x31c              // =796
  a1683c: 1b007c40     	mul	w0, w2, w0
  a16840: 11054000     	add	w0, w0, #0x150
  a16844: 93407c00     	sxtw	x0, w0
  a16848: 8b000020     	add	x0, x1, x0
  a1684c: b9400400     	ldr	w0, [x0, #0x4]
  a16850: f100001f     	cmp	x0, #0x0
  a16854: 54000421     	b.ne	0xa168d8 <PlayerCmd_getCurrentOffhand(scr_entref_t)+0x104>
  a16858: b9442be1     	ldr	w1, [sp, #0x428]
  a1685c: 90003ea0     	adrp	x0, 0x11ea000 <NAN+0x440>
  a16860: 11136000     	add	w0, w0, #0x4d8
  a16864: 94133d61     	bl	0xee5de8 <va(char*, ...)>
  a16868: b90427e0     	str	w0, [sp, #0x424]
  a1686c: 90007740     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  a16870: b9478c00     	ldr	w0, [x0, #0x78c]
  a16874: 12800001     	mov	w1, #-0x1               // =-1
  a16878: b9000c01     	str	w1, [x0, #0xc]
  a1687c: b94427e1     	ldr	w1, [sp, #0x424]
  a16880: 52800000     	mov	w0, #0x0                // =0
  a16884: 97eb1250     	bl	0x4db1c4 <Scr_SetErrorMessage(int, char*)>
  a16888: f0007760     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a1688c: b94c0c00     	ldr	w0, [x0, #0xc0c]
  a16890: 3900581f     	strb	wzr, [x0, #0x16]
  a16894: 52800000     	mov	w0, #0x0                // =0
  a16898: 97eaddd6     	bl	0x4cdff0 <Scr_ErrorInternal(int)>
  a1689c: 1400000f     	b	0xa168d8 <PlayerCmd_getCurrentOffhand(scr_entref_t)+0x104>
  a168a0: 90007740     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  a168a4: b9478c00     	ldr	w0, [x0, #0x78c]
  a168a8: 12800001     	mov	w1, #-0x1               // =-1
  a168ac: b9000c01     	str	w1, [x0, #0xc]
  a168b0: 90003ea0     	adrp	x0, 0x11ea000 <NAN+0x440>
  a168b4: 1113e001     	add	w1, w0, #0x4f8
  a168b8: 52800000     	mov	w0, #0x0                // =0
  a168bc: 97eb1242     	bl	0x4db1c4 <Scr_SetErrorMessage(int, char*)>
  a168c0: f0007760     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a168c4: b94c0c00     	ldr	w0, [x0, #0xc0c]
  a168c8: 3900581f     	strb	wzr, [x0, #0x16]
  a168cc: 52800000     	mov	w0, #0x0                // =0
  a168d0: 97eaddc8     	bl	0x4cdff0 <Scr_ErrorInternal(int)>
  a168d4: b9042fff     	str	wzr, [sp, #0x42c]
  a168d8: b9442fe0     	ldr	w0, [sp, #0x42c]
  a168dc: b9415400     	ldr	w0, [x0, #0x154]
  a168e0: b90423e0     	str	w0, [sp, #0x420]
  a168e4: b94423e0     	ldr	w0, [sp, #0x420]
  a168e8: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  a168ec: b9541000     	ldr	w0, [x0, #0x1410]
  a168f0: 7100001f     	cmp	w0, #0x0
  a168f4: 540001a1     	b.ne	0xa16928 <PlayerCmd_getCurrentOffhand(scr_entref_t)+0x154>
  a168f8: b94423e0     	ldr	w0, [sp, #0x420]
  a168fc: b941a400     	ldr	w0, [x0, #0x1a4]
  a16900: 12001c00     	and	w0, w0, #0xff
  a16904: b9042be0     	str	w0, [sp, #0x428]
  a16908: b9442be0     	ldr	w0, [sp, #0x428]
  a1690c: 7100001f     	cmp	w0, #0x0
  a16910: 540000c0     	b.eq	0xa16928 <PlayerCmd_getCurrentOffhand(scr_entref_t)+0x154>
  a16914: b9442be0     	ldr	w0, [sp, #0x428]
  a16918: 7103fc1f     	cmp	w0, #0xff
  a1691c: 54000060     	b.eq	0xa16928 <PlayerCmd_getCurrentOffhand(scr_entref_t)+0x154>
  a16920: 52800020     	mov	w0, #0x1                // =1
  a16924: 14000002     	b	0xa1692c <PlayerCmd_getCurrentOffhand(scr_entref_t)+0x158>
  a16928: 52800000     	mov	w0, #0x0                // =0
  a1692c: 12000000     	and	w0, w0, #0x1
  a16930: 7100001f     	cmp	w0, #0x0
  a16934: 54000140     	b.eq	0xa1695c <PlayerCmd_getCurrentOffhand(scr_entref_t)+0x188>
  a16938: 910083e1     	add	x1, sp, #0x20
  a1693c: b94423e0     	ldr	w0, [sp, #0x420]
  a16940: b941a400     	ldr	w0, [x0, #0x1a4]
  a16944: 97e31700     	bl	0x2dc544 <BG_GetWeaponName(Weapon, char*)>
  a16948: b90427e0     	str	w0, [sp, #0x424]
  a1694c: b94427e1     	ldr	w1, [sp, #0x424]
  a16950: 52800000     	mov	w0, #0x0                // =0
  a16954: 97fc23ea     	bl	0x91f8fc <Scr_AddString(int, char*)>
  a16958: 14000006     	b	0xa16970 <PlayerCmd_getCurrentOffhand(scr_entref_t)+0x19c>
  a1695c: 90003ea0     	adrp	x0, 0x11ea000 <NAN+0x440>
  a16960: 11142001     	add	w1, w0, #0x508
  a16964: 52800000     	mov	w0, #0x0                // =0
  a16968: 97fc23e5     	bl	0x91f8fc <Scr_AddString(int, char*)>
  a1696c: d503201f     	nop
  a16970: a9407bfd     	ldp	x29, x30, [sp]
  a16974: 9110c3ff     	add	sp, sp, #0x430
  a16978: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

00871184 <PlayerCmd_GetWeaponAmmoStock(scr_entref_t)>:
  871184: a9bc7bfd     	stp	x29, x30, [sp, #-0x40]!
  871188: 910003fd     	mov	x29, sp
  87118c: f9000fe0     	str	x0, [sp, #0x18]
  871190: 910063e0     	add	x0, sp, #0x18
  871194: 2a0003e0     	mov	w0, w0
  871198: b9400000     	ldr	w0, [x0]
  87119c: 53107c00     	lsr	w0, w0, #16
  8711a0: 7100001f     	cmp	w0, #0x0
  8711a4: 54000541     	b.ne	0x87124c <PlayerCmd_GetWeaponAmmoStock(scr_entref_t)+0xc8>
  8711a8: 910063e0     	add	x0, sp, #0x18
  8711ac: 2a0003e0     	mov	w0, w0
  8711b0: b9400000     	ldr	w0, [x0]
  8711b4: 12003c00     	and	w0, w0, #0xffff
  8711b8: b90037e0     	str	w0, [sp, #0x34]
  8711bc: b94037e1     	ldr	w1, [sp, #0x34]
  8711c0: 52806380     	mov	w0, #0x31c              // =796
  8711c4: 1b007c21     	mul	w1, w1, w0
  8711c8: d0008480     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  8711cc: b947d400     	ldr	w0, [x0, #0x7d4]
  8711d0: 0b000020     	add	w0, w1, w0
  8711d4: b9003be0     	str	w0, [sp, #0x38]
  8711d8: d0008481     	adrp	x1, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  8711dc: b947d421     	ldr	w1, [x1, #0x7d4]
  8711e0: b94037e2     	ldr	w2, [sp, #0x34]
  8711e4: 52806380     	mov	w0, #0x31c              // =796
  8711e8: 1b007c40     	mul	w0, w2, w0
  8711ec: 11054000     	add	w0, w0, #0x150
  8711f0: 93407c00     	sxtw	x0, w0
  8711f4: 8b000020     	add	x0, x1, x0
  8711f8: b9400400     	ldr	w0, [x0, #0x4]
  8711fc: f100001f     	cmp	x0, #0x0
  871200: 54000421     	b.ne	0x871284 <PlayerCmd_GetWeaponAmmoStock(scr_entref_t)+0x100>
  871204: b94037e1     	ldr	w1, [sp, #0x34]
  871208: 90004b00     	adrp	x0, 0x11d1000 <NAN+0x138>
  87120c: 113f6000     	add	w0, w0, #0xfd8
  871210: 9419d2f6     	bl	0xee5de8 <va(char*, ...)>
  871214: b9003fe0     	str	w0, [sp, #0x3c]
  871218: b0008460     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  87121c: b9478c00     	ldr	w0, [x0, #0x78c]
  871220: 12800001     	mov	w1, #-0x1               // =-1
  871224: b9000c01     	str	w1, [x0, #0xc]
  871228: b9403fe1     	ldr	w1, [sp, #0x3c]
  87122c: 52800000     	mov	w0, #0x0                // =0
  871230: 97f1a7e5     	bl	0x4db1c4 <Scr_SetErrorMessage(int, char*)>
  871234: 900084a0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  871238: b94c0c00     	ldr	w0, [x0, #0xc0c]
  87123c: 3900581f     	strb	wzr, [x0, #0x16]
  871240: 52800000     	mov	w0, #0x0                // =0
  871244: 97f1736b     	bl	0x4cdff0 <Scr_ErrorInternal(int)>
  871248: 1400000f     	b	0x871284 <PlayerCmd_GetWeaponAmmoStock(scr_entref_t)+0x100>
  87124c: b0008460     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  871250: b9478c00     	ldr	w0, [x0, #0x78c]
  871254: 12800001     	mov	w1, #-0x1               // =-1
  871258: b9000c01     	str	w1, [x0, #0xc]
  87125c: 90004b00     	adrp	x0, 0x11d1000 <NAN+0x138>
  871260: 113fe001     	add	w1, w0, #0xff8
  871264: 52800000     	mov	w0, #0x0                // =0
  871268: 97f1a7d7     	bl	0x4db1c4 <Scr_SetErrorMessage(int, char*)>
  87126c: 900084a0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  871270: b94c0c00     	ldr	w0, [x0, #0xc0c]
  871274: 3900581f     	strb	wzr, [x0, #0x16]
  871278: 52800000     	mov	w0, #0x0                // =0
  87127c: 97f1735d     	bl	0x4cdff0 <Scr_ErrorInternal(int)>
  871280: b9003bff     	str	wzr, [sp, #0x38]
  871284: 52800001     	mov	w1, #0x0                // =0
  871288: 52800000     	mov	w0, #0x0                // =0
  87128c: 9402c20b     	bl	0x921ab8 <Scr_GetConstString(int, unsigned int)>
  871290: b90037e0     	str	w0, [sp, #0x34]
  871294: b94037e0     	ldr	w0, [sp, #0x34]
  871298: 7100001f     	cmp	w0, #0x0
  87129c: 54000061     	b.ne	0x8712a8 <PlayerCmd_GetWeaponAmmoStock(scr_entref_t)+0x124>
  8712a0: b9003fff     	str	wzr, [sp, #0x3c]
  8712a4: 1400000d     	b	0x8712d8 <PlayerCmd_GetWeaponAmmoStock(scr_entref_t)+0x154>
  8712a8: d0008480     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  8712ac: b945d800     	ldr	w0, [x0, #0x5d8]
  8712b0: b9400002     	ldr	w2, [x0]
  8712b4: b94037e1     	ldr	w1, [sp, #0x34]
  8712b8: 2a0103e0     	mov	w0, w1
  8712bc: 531f7800     	lsl	w0, w0, #1
  8712c0: 0b010000     	add	w0, w0, w1
  8712c4: 531d7000     	lsl	w0, w0, #3
  8712c8: 11001000     	add	w0, w0, #0x4
  8712cc: 2a0203e1     	mov	w1, w2
  8712d0: 0b010000     	add	w0, w0, w1
  8712d4: b9003fe0     	str	w0, [sp, #0x3c]
  8712d8: 90008481     	adrp	x1, 0x1901000 <_GLOBAL_OFFSET_TABLE_+0x4a98>
  8712dc: b94cd821     	ldr	w1, [x1, #0xcd8]
  8712e0: b9403fe0     	ldr	w0, [sp, #0x3c]
  8712e4: 97e9d932     	bl	0x2e77ac <BG_GetWeaponForFullName(char*, Weapon (*)(char*))>
  8712e8: b9002be0     	str	w0, [sp, #0x28]
  8712ec: b9402be0     	ldr	w0, [sp, #0x28]
  8712f0: 7100001f     	cmp	w0, #0x0
  8712f4: 54000440     	b.eq	0x87137c <PlayerCmd_GetWeaponAmmoStock(scr_entref_t)+0x1f8>
  8712f8: b9402be0     	ldr	w0, [sp, #0x28]
  8712fc: 12001c00     	and	w0, w0, #0xff
  871300: 7100001f     	cmp	w0, #0x0
  871304: 540003c0     	b.eq	0x87137c <PlayerCmd_GetWeaponAmmoStock(scr_entref_t)+0x1f8>
  871308: b9402be0     	ldr	w0, [sp, #0x28]
  87130c: 12001c00     	and	w0, w0, #0xff
  871310: d00084a1     	adrp	x1, 0x1907000 <_GLOBAL_OFFSET_TABLE_+0xaa98>
  871314: b94e3c21     	ldr	w1, [x1, #0xe3c]
  871318: 531e7400     	lsl	w0, w0, #2
  87131c: 93407c00     	sxtw	x0, w0
  871320: b8606820     	ldr	w0, [x1, x0]
  871324: b9400800     	ldr	w0, [x0, #0x8]
  871328: 39591400     	ldrb	w0, [x0, #0x645]
  87132c: 7100001f     	cmp	w0, #0x0
  871330: 54000140     	b.eq	0x871358 <PlayerCmd_GetWeaponAmmoStock(scr_entref_t)+0x1d4>
  871334: b9403be0     	ldr	w0, [sp, #0x38]
  871338: b9415400     	ldr	w0, [x0, #0x154]
  87133c: b9402be1     	ldr	w1, [sp, #0x28]
  871340: 97e9c901     	bl	0x2e3744 <BG_GetAmmoInClip(playerState_s*, Weapon)>
  871344: b90033e0     	str	w0, [sp, #0x30]
  871348: b94033e1     	ldr	w1, [sp, #0x30]
  87134c: 52800000     	mov	w0, #0x0                // =0
  871350: 97e4daf1     	bl	0x1a7f14 <void Scr_AddInt<scriptInstance_t__enumerators, int>(scriptInstance_t__enumerators, int)>
  871354: 1400000e     	b	0x87138c <PlayerCmd_GetWeaponAmmoStock(scr_entref_t)+0x208>
  871358: b9403be0     	ldr	w0, [sp, #0x38]
  87135c: b9415400     	ldr	w0, [x0, #0x154]
  871360: b9402be1     	ldr	w1, [sp, #0x28]
  871364: 97e9c91c     	bl	0x2e37d4 <BG_GetAmmoNotInClip(playerState_s*, Weapon)>
  871368: b90033e0     	str	w0, [sp, #0x30]
  87136c: b94033e1     	ldr	w1, [sp, #0x30]
  871370: 52800000     	mov	w0, #0x0                // =0
  871374: 97e4dae8     	bl	0x1a7f14 <void Scr_AddInt<scriptInstance_t__enumerators, int>(scriptInstance_t__enumerators, int)>
  871378: 14000005     	b	0x87138c <PlayerCmd_GetWeaponAmmoStock(scr_entref_t)+0x208>
  87137c: 52800001     	mov	w1, #0x0                // =0
  871380: 52800000     	mov	w0, #0x0                // =0
  871384: 97e4dae4     	bl	0x1a7f14 <void Scr_AddInt<scriptInstance_t__enumerators, int>(scriptInstance_t__enumerators, int)>
  871388: d503201f     	nop
  87138c: a8c47bfd     	ldp	x29, x30, [sp], #0x40
  871390: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

0090bd48 <Scr_PlutoGetFunction_NotRetail(int, char**, int*, int*, int*)>:
  90bd48: a9bc7bfd     	stp	x29, x30, [sp, #-0x40]!
  90bd4c: 910003fd     	mov	x29, sp
  90bd50: b9002fe0     	str	w0, [sp, #0x2c]
  90bd54: b9002be1     	str	w1, [sp, #0x28]
  90bd58: b90027e2     	str	w2, [sp, #0x24]
  90bd5c: b90023e3     	str	w3, [sp, #0x20]
  90bd60: b9001fe4     	str	w4, [sp, #0x1c]
  90bd64: b9003fff     	str	wzr, [sp, #0x3c]
  90bd68: 1400003b     	b	0x90be54 <Scr_PlutoGetFunction_NotRetail(int, char**, int*, int*, int*)+0x10c>
  90bd6c: b9403fe1     	ldr	w1, [sp, #0x3c]
  90bd70: 2a0103e0     	mov	w0, w1
  90bd74: 531e7400     	lsl	w0, w0, #2
  90bd78: 0b010000     	add	w0, w0, w1
  90bd7c: 531e7400     	lsl	w0, w0, #2
  90bd80: d00076a1     	adrp	x1, 0x17e1000 <__preinit_array_start>
  90bd84: 11024021     	add	w1, w1, #0x90
  90bd88: 0b010000     	add	w0, w0, w1
  90bd8c: b90037e0     	str	w0, [sp, #0x34]
  90bd90: b9402fe0     	ldr	w0, [sp, #0x2c]
  90bd94: 7100041f     	cmp	w0, #0x1
  90bd98: 540000a1     	b.ne	0x90bdac <Scr_PlutoGetFunction_NotRetail(int, char**, int*, int*, int*)+0x64>
  90bd9c: b94037e0     	ldr	w0, [sp, #0x34]
  90bda0: b9400800     	ldr	w0, [x0, #0x8]
  90bda4: b9003be0     	str	w0, [sp, #0x38]
  90bda8: 14000004     	b	0x90bdb8 <Scr_PlutoGetFunction_NotRetail(int, char**, int*, int*, int*)+0x70>
  90bdac: b94037e0     	ldr	w0, [sp, #0x34]
  90bdb0: b9400400     	ldr	w0, [x0, #0x4]
  90bdb4: b9003be0     	str	w0, [sp, #0x38]
  90bdb8: b9403be0     	ldr	w0, [sp, #0x38]
  90bdbc: 7100001f     	cmp	w0, #0x0
  90bdc0: 540001c0     	b.eq	0x90bdf8 <Scr_PlutoGetFunction_NotRetail(int, char**, int*, int*, int*)+0xb0>
  90bdc4: b9402be0     	ldr	w0, [sp, #0x28]
  90bdc8: b9400002     	ldr	w2, [x0]
  90bdcc: b94037e0     	ldr	w0, [sp, #0x34]
  90bdd0: b9400000     	ldr	w0, [x0]
  90bdd4: 2a0003e1     	mov	w1, w0
  90bdd8: 2a0203e0     	mov	w0, w2
  90bddc: 97fff1d4     	bl	0x90852c <scrcustom_iequals(char const*, char const*)>
  90bde0: 12001c00     	and	w0, w0, #0xff
  90bde4: 12000000     	and	w0, w0, #0x1
  90bde8: 7100001f     	cmp	w0, #0x0
  90bdec: 54000060     	b.eq	0x90bdf8 <Scr_PlutoGetFunction_NotRetail(int, char**, int*, int*, int*)+0xb0>
  90bdf0: 52800020     	mov	w0, #0x1                // =1
  90bdf4: 14000002     	b	0x90bdfc <Scr_PlutoGetFunction_NotRetail(int, char**, int*, int*, int*)+0xb4>
  90bdf8: 52800000     	mov	w0, #0x0                // =0
  90bdfc: 12000000     	and	w0, w0, #0x1
  90be00: 7100001f     	cmp	w0, #0x0
  90be04: 54000220     	b.eq	0x90be48 <Scr_PlutoGetFunction_NotRetail(int, char**, int*, int*, int*)+0x100>
  90be08: b94037e0     	ldr	w0, [sp, #0x34]
  90be0c: b9400001     	ldr	w1, [x0]
  90be10: b9402be0     	ldr	w0, [sp, #0x28]
  90be14: b9000001     	str	w1, [x0]
  90be18: b94027e0     	ldr	w0, [sp, #0x24]
  90be1c: b900001f     	str	wzr, [x0]
  90be20: b94037e0     	ldr	w0, [sp, #0x34]
  90be24: b9400c01     	ldr	w1, [x0, #0xc]
  90be28: b94023e0     	ldr	w0, [sp, #0x20]
  90be2c: b9000001     	str	w1, [x0]
  90be30: b94037e0     	ldr	w0, [sp, #0x34]
  90be34: b9401001     	ldr	w1, [x0, #0x10]
  90be38: b9401fe0     	ldr	w0, [sp, #0x1c]
  90be3c: b9000001     	str	w1, [x0]
  90be40: b9403be0     	ldr	w0, [sp, #0x38]
  90be44: 14000008     	b	0x90be64 <Scr_PlutoGetFunction_NotRetail(int, char**, int*, int*, int*)+0x11c>
  90be48: b9403fe0     	ldr	w0, [sp, #0x3c]
  90be4c: 11000400     	add	w0, w0, #0x1
  90be50: b9003fe0     	str	w0, [sp, #0x3c]
  90be54: b9403fe0     	ldr	w0, [sp, #0x3c]
  90be58: 7100181f     	cmp	w0, #0x6
  90be5c: 54fff88d     	b.le	0x90bd6c <Scr_PlutoGetFunction_NotRetail(int, char**, int*, int*, int*)+0x24>
  90be60: d2800000     	mov	x0, #0x0                // =0
  90be64: a8c47bfd     	ldp	x29, x30, [sp], #0x40
  90be68: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

00a1a084 <PlayerCmd_setOffhandPrimaryClass(scr_entref_t)>:
  a1a084: a9bc7bfd     	stp	x29, x30, [sp, #-0x40]!
  a1a088: 910003fd     	mov	x29, sp
  a1a08c: f9000fe0     	str	x0, [sp, #0x18]
  a1a090: 910063e0     	add	x0, sp, #0x18
  a1a094: 2a0003e0     	mov	w0, w0
  a1a098: b9400000     	ldr	w0, [x0]
  a1a09c: 53107c00     	lsr	w0, w0, #16
  a1a0a0: 7100001f     	cmp	w0, #0x0
  a1a0a4: 54000541     	b.ne	0xa1a14c <PlayerCmd_setOffhandPrimaryClass(scr_entref_t)+0xc8>
  a1a0a8: 910063e0     	add	x0, sp, #0x18
  a1a0ac: 2a0003e0     	mov	w0, w0
  a1a0b0: b9400000     	ldr	w0, [x0]
  a1a0b4: 12003c00     	and	w0, w0, #0xffff
  a1a0b8: b90037e0     	str	w0, [sp, #0x34]
  a1a0bc: b94037e1     	ldr	w1, [sp, #0x34]
  a1a0c0: 52806380     	mov	w0, #0x31c              // =796
  a1a0c4: 1b007c21     	mul	w1, w1, w0
  a1a0c8: b0007740     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  a1a0cc: b947d400     	ldr	w0, [x0, #0x7d4]
  a1a0d0: 0b000020     	add	w0, w1, w0
  a1a0d4: b9003be0     	str	w0, [sp, #0x38]
  a1a0d8: b0007741     	adrp	x1, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  a1a0dc: b947d421     	ldr	w1, [x1, #0x7d4]
  a1a0e0: b94037e2     	ldr	w2, [sp, #0x34]
  a1a0e4: 52806380     	mov	w0, #0x31c              // =796
  a1a0e8: 1b007c40     	mul	w0, w2, w0
  a1a0ec: 11054000     	add	w0, w0, #0x150
  a1a0f0: 93407c00     	sxtw	x0, w0
  a1a0f4: 8b000020     	add	x0, x1, x0
  a1a0f8: b9400400     	ldr	w0, [x0, #0x4]
  a1a0fc: f100001f     	cmp	x0, #0x0
  a1a100: 54000421     	b.ne	0xa1a184 <PlayerCmd_setOffhandPrimaryClass(scr_entref_t)+0x100>
  a1a104: b94037e1     	ldr	w1, [sp, #0x34]
  a1a108: 90003e80     	adrp	x0, 0x11ea000 <NAN+0x440>
  a1a10c: 11136000     	add	w0, w0, #0x4d8
  a1a110: 94132f36     	bl	0xee5de8 <va(char*, ...)>
  a1a114: b9003fe0     	str	w0, [sp, #0x3c]
  a1a118: 90007720     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  a1a11c: b9478c00     	ldr	w0, [x0, #0x78c]
  a1a120: 12800001     	mov	w1, #-0x1               // =-1
  a1a124: b9000c01     	str	w1, [x0, #0xc]
  a1a128: b9403fe1     	ldr	w1, [sp, #0x3c]
  a1a12c: 52800000     	mov	w0, #0x0                // =0
  a1a130: 97eb0425     	bl	0x4db1c4 <Scr_SetErrorMessage(int, char*)>
  a1a134: f0007740     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a1a138: b94c0c00     	ldr	w0, [x0, #0xc0c]
  a1a13c: 3900581f     	strb	wzr, [x0, #0x16]
  a1a140: 52800000     	mov	w0, #0x0                // =0
  a1a144: 97eacfab     	bl	0x4cdff0 <Scr_ErrorInternal(int)>
  a1a148: 1400000f     	b	0xa1a184 <PlayerCmd_setOffhandPrimaryClass(scr_entref_t)+0x100>
  a1a14c: 90007720     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  a1a150: b9478c00     	ldr	w0, [x0, #0x78c]
  a1a154: 12800001     	mov	w1, #-0x1               // =-1
  a1a158: b9000c01     	str	w1, [x0, #0xc]
  a1a15c: 90003e80     	adrp	x0, 0x11ea000 <NAN+0x440>
  a1a160: 1113e001     	add	w1, w0, #0x4f8
  a1a164: 52800000     	mov	w0, #0x0                // =0
  a1a168: 97eb0417     	bl	0x4db1c4 <Scr_SetErrorMessage(int, char*)>
  a1a16c: f0007740     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a1a170: b94c0c00     	ldr	w0, [x0, #0xc0c]
  a1a174: 3900581f     	strb	wzr, [x0, #0x16]
  a1a178: 52800000     	mov	w0, #0x0                // =0
  a1a17c: 97eacf9d     	bl	0x4cdff0 <Scr_ErrorInternal(int)>
  a1a180: b9003bff     	str	wzr, [sp, #0x38]
  a1a184: 52800001     	mov	w1, #0x0                // =0
  a1a188: 52800000     	mov	w0, #0x0                // =0
  a1a18c: 97fc1e4b     	bl	0x921ab8 <Scr_GetConstString(int, unsigned int)>
  a1a190: b90037e0     	str	w0, [sp, #0x34]
  a1a194: b94037e0     	ldr	w0, [sp, #0x34]
  a1a198: 7100001f     	cmp	w0, #0x0
  a1a19c: 54000061     	b.ne	0xa1a1a8 <PlayerCmd_setOffhandPrimaryClass(scr_entref_t)+0x124>
  a1a1a0: b9003fff     	str	wzr, [sp, #0x3c]
  a1a1a4: 1400000d     	b	0xa1a1d8 <PlayerCmd_setOffhandPrimaryClass(scr_entref_t)+0x154>
  a1a1a8: b0007740     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  a1a1ac: b945d800     	ldr	w0, [x0, #0x5d8]
  a1a1b0: b9400002     	ldr	w2, [x0]
  a1a1b4: b94037e1     	ldr	w1, [sp, #0x34]
  a1a1b8: 2a0103e0     	mov	w0, w1
  a1a1bc: 531f7800     	lsl	w0, w0, #1
  a1a1c0: 0b010000     	add	w0, w0, w1
  a1a1c4: 531d7000     	lsl	w0, w0, #3
  a1a1c8: 11001000     	add	w0, w0, #0x4
  a1a1cc: 2a0203e1     	mov	w1, w2
  a1a1d0: 0b010000     	add	w0, w0, w1
  a1a1d4: b9003fe0     	str	w0, [sp, #0x3c]
  a1a1d8: b9403fe0     	ldr	w0, [sp, #0x3c]
  a1a1dc: 97e3352a     	bl	0x2e7684 <BG_FindWeaponForName(char*)>
  a1a1e0: b9002be0     	str	w0, [sp, #0x28]
  a1a1e4: b9402be0     	ldr	w0, [sp, #0x28]
  a1a1e8: 12001c00     	and	w0, w0, #0xff
  a1a1ec: b0007761     	adrp	x1, 0x1907000 <_GLOBAL_OFFSET_TABLE_+0xaa98>
  a1a1f0: b94e3c21     	ldr	w1, [x1, #0xe3c]
  a1a1f4: 531e7400     	lsl	w0, w0, #2
  a1a1f8: 93407c00     	sxtw	x0, w0
  a1a1fc: b8606820     	ldr	w0, [x1, x0]
  a1a200: b9400800     	ldr	w0, [x0, #0x8]
  a1a204: b9406400     	ldr	w0, [x0, #0x64]
  a1a208: 7100041f     	cmp	w0, #0x1
  a1a20c: 54000561     	b.ne	0xa1a2b8 <PlayerCmd_setOffhandPrimaryClass(scr_entref_t)+0x234>
  a1a210: b9402be0     	ldr	w0, [sp, #0x28]
  a1a214: 12001c00     	and	w0, w0, #0xff
  a1a218: b0007761     	adrp	x1, 0x1907000 <_GLOBAL_OFFSET_TABLE_+0xaa98>
  a1a21c: b94e3c21     	ldr	w1, [x1, #0xe3c]
  a1a220: 531e7400     	lsl	w0, w0, #2
  a1a224: 93407c00     	sxtw	x0, w0
  a1a228: b8606820     	ldr	w0, [x1, x0]
  a1a22c: b9400800     	ldr	w0, [x0, #0x8]
  a1a230: b9406000     	ldr	w0, [x0, #0x60]
  a1a234: b90033e0     	str	w0, [sp, #0x30]
  a1a238: b94033e0     	ldr	w0, [sp, #0x30]
  a1a23c: 7100041f     	cmp	w0, #0x1
  a1a240: 540002e0     	b.eq	0xa1a29c <PlayerCmd_setOffhandPrimaryClass(scr_entref_t)+0x218>
  a1a244: b94033e0     	ldr	w0, [sp, #0x30]
  a1a248: 7100101f     	cmp	w0, #0x4
  a1a24c: 54000160     	b.eq	0xa1a278 <PlayerCmd_setOffhandPrimaryClass(scr_entref_t)+0x1f4>
  a1a250: 90003e80     	adrp	x0, 0x11ea000 <NAN+0x440>
  a1a254: 111d0001     	add	w1, w0, #0x740
  a1a258: 52800000     	mov	w0, #0x0                // =0
  a1a25c: 97eb03da     	bl	0x4db1c4 <Scr_SetErrorMessage(int, char*)>
  a1a260: f0007740     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a1a264: b94c0c00     	ldr	w0, [x0, #0xc0c]
  a1a268: 3900581f     	strb	wzr, [x0, #0x16]
  a1a26c: 52800000     	mov	w0, #0x0                // =0
  a1a270: 97eacf60     	bl	0x4cdff0 <Scr_ErrorInternal(int)>
  a1a274: 14000012     	b	0xa1a2bc <PlayerCmd_setOffhandPrimaryClass(scr_entref_t)+0x238>
  a1a278: b9403be0     	ldr	w0, [sp, #0x38]
  a1a27c: b9415400     	ldr	w0, [x0, #0x154]
  a1a280: 52800021     	mov	w1, #0x1                // =1
  a1a284: b901ac01     	str	w1, [x0, #0x1ac]
  a1a288: 90003e80     	adrp	x0, 0x11ea000 <NAN+0x440>
  a1a28c: 111dc001     	add	w1, w0, #0x770
  a1a290: 52800000     	mov	w0, #0x0                // =0
  a1a294: 97fc159a     	bl	0x91f8fc <Scr_AddString(int, char*)>
  a1a298: 14000009     	b	0xa1a2bc <PlayerCmd_setOffhandPrimaryClass(scr_entref_t)+0x238>
  a1a29c: b9403be0     	ldr	w0, [sp, #0x38]
  a1a2a0: b9415400     	ldr	w0, [x0, #0x154]
  a1a2a4: b901ac1f     	str	wzr, [x0, #0x1ac]
  a1a2a8: 90003e80     	adrp	x0, 0x11ea000 <NAN+0x440>
  a1a2ac: 111de001     	add	w1, w0, #0x778
  a1a2b0: 52800000     	mov	w0, #0x0                // =0
  a1a2b4: 97fc1592     	bl	0x91f8fc <Scr_AddString(int, char*)>
  a1a2b8: d503201f     	nop
  a1a2bc: a8c47bfd     	ldp	x29, x30, [sp], #0x40
  a1a2c0: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

00a17ac4 <PlayerCmd_GetWeaponsListPrimaries(scr_entref_t)>:
  a17ac4: d11103ff     	sub	sp, sp, #0x440
  a17ac8: a9007bfd     	stp	x29, x30, [sp]
  a17acc: 910003fd     	mov	x29, sp
  a17ad0: f9000fe0     	str	x0, [sp, #0x18]
  a17ad4: 910063e0     	add	x0, sp, #0x18
  a17ad8: 2a0003e0     	mov	w0, w0
  a17adc: b9400000     	ldr	w0, [x0]
  a17ae0: 53107c00     	lsr	w0, w0, #16
  a17ae4: 7100001f     	cmp	w0, #0x0
  a17ae8: 54000541     	b.ne	0xa17b90 <PlayerCmd_GetWeaponsListPrimaries(scr_entref_t)+0xcc>
  a17aec: 910063e0     	add	x0, sp, #0x18
  a17af0: 2a0003e0     	mov	w0, w0
  a17af4: b9400000     	ldr	w0, [x0]
  a17af8: 12003c00     	and	w0, w0, #0xffff
  a17afc: b90433e0     	str	w0, [sp, #0x430]
  a17b00: b94433e1     	ldr	w1, [sp, #0x430]
  a17b04: 52806380     	mov	w0, #0x31c              // =796
  a17b08: 1b007c21     	mul	w1, w1, w0
  a17b0c: 90007760     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  a17b10: b947d400     	ldr	w0, [x0, #0x7d4]
  a17b14: 0b000020     	add	w0, w1, w0
  a17b18: b9043be0     	str	w0, [sp, #0x438]
  a17b1c: 90007761     	adrp	x1, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  a17b20: b947d421     	ldr	w1, [x1, #0x7d4]
  a17b24: b94433e2     	ldr	w2, [sp, #0x430]
  a17b28: 52806380     	mov	w0, #0x31c              // =796
  a17b2c: 1b007c40     	mul	w0, w2, w0
  a17b30: 11054000     	add	w0, w0, #0x150
  a17b34: 93407c00     	sxtw	x0, w0
  a17b38: 8b000020     	add	x0, x1, x0
  a17b3c: b9400400     	ldr	w0, [x0, #0x4]
  a17b40: f100001f     	cmp	x0, #0x0
  a17b44: 54000421     	b.ne	0xa17bc8 <PlayerCmd_GetWeaponsListPrimaries(scr_entref_t)+0x104>
  a17b48: b94433e1     	ldr	w1, [sp, #0x430]
  a17b4c: f0003e80     	adrp	x0, 0x11ea000 <NAN+0x440>
  a17b50: 11136000     	add	w0, w0, #0x4d8
  a17b54: 941338a5     	bl	0xee5de8 <va(char*, ...)>
  a17b58: b9042fe0     	str	w0, [sp, #0x42c]
  a17b5c: f0007720     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  a17b60: b9478c00     	ldr	w0, [x0, #0x78c]
  a17b64: 12800001     	mov	w1, #-0x1               // =-1
  a17b68: b9000c01     	str	w1, [x0, #0xc]
  a17b6c: b9442fe1     	ldr	w1, [sp, #0x42c]
  a17b70: 52800000     	mov	w0, #0x0                // =0
  a17b74: 97eb0d94     	bl	0x4db1c4 <Scr_SetErrorMessage(int, char*)>
  a17b78: d0007760     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a17b7c: b94c0c00     	ldr	w0, [x0, #0xc0c]
  a17b80: 3900581f     	strb	wzr, [x0, #0x16]
  a17b84: 52800000     	mov	w0, #0x0                // =0
  a17b88: 97ead91a     	bl	0x4cdff0 <Scr_ErrorInternal(int)>
  a17b8c: 1400000f     	b	0xa17bc8 <PlayerCmd_GetWeaponsListPrimaries(scr_entref_t)+0x104>
  a17b90: f0007720     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  a17b94: b9478c00     	ldr	w0, [x0, #0x78c]
  a17b98: 12800001     	mov	w1, #-0x1               // =-1
  a17b9c: b9000c01     	str	w1, [x0, #0xc]
  a17ba0: f0003e80     	adrp	x0, 0x11ea000 <NAN+0x440>
  a17ba4: 1113e001     	add	w1, w0, #0x4f8
  a17ba8: 52800000     	mov	w0, #0x0                // =0
  a17bac: 97eb0d86     	bl	0x4db1c4 <Scr_SetErrorMessage(int, char*)>
  a17bb0: d0007760     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a17bb4: b94c0c00     	ldr	w0, [x0, #0xc0c]
  a17bb8: 3900581f     	strb	wzr, [x0, #0x16]
  a17bbc: 52800000     	mov	w0, #0x0                // =0
  a17bc0: 97ead90c     	bl	0x4cdff0 <Scr_ErrorInternal(int)>
  a17bc4: b9043bff     	str	wzr, [sp, #0x438]
  a17bc8: 52800000     	mov	w0, #0x0                // =0
  a17bcc: 97fc2e33     	bl	0x923498 <Scr_MakeArray(int)>
  a17bd0: b90437ff     	str	wzr, [sp, #0x434]
  a17bd4: b9443be0     	ldr	w0, [sp, #0x438]
  a17bd8: b9415400     	ldr	w0, [x0, #0x154]
  a17bdc: 11092000     	add	w0, w0, #0x248
  a17be0: 2a0003e0     	mov	w0, w0
  a17be4: 2a0003e1     	mov	w1, w0
  a17be8: b94437e0     	ldr	w0, [sp, #0x434]
  a17bec: 0b000020     	add	w0, w1, w0
  a17bf0: 2a0003e0     	mov	w0, w0
  a17bf4: b9400000     	ldr	w0, [x0]
  a17bf8: b90423e0     	str	w0, [sp, #0x420]
  a17bfc: b94423e0     	ldr	w0, [sp, #0x420]
  a17c00: 7100001f     	cmp	w0, #0x0
  a17c04: 54000460     	b.eq	0xa17c90 <PlayerCmd_GetWeaponsListPrimaries(scr_entref_t)+0x1cc>
  a17c08: b94423e0     	ldr	w0, [sp, #0x420]
  a17c0c: 12001c00     	and	w0, w0, #0xff
  a17c10: 7100001f     	cmp	w0, #0x0
  a17c14: 540003e0     	b.eq	0xa17c90 <PlayerCmd_GetWeaponsListPrimaries(scr_entref_t)+0x1cc>
  a17c18: b94423e0     	ldr	w0, [sp, #0x420]
  a17c1c: 12001c00     	and	w0, w0, #0xff
  a17c20: 90007781     	adrp	x1, 0x1907000 <_GLOBAL_OFFSET_TABLE_+0xaa98>
  a17c24: b94e3c21     	ldr	w1, [x1, #0xe3c]
  a17c28: 531e7400     	lsl	w0, w0, #2
  a17c2c: 93407c00     	sxtw	x0, w0
  a17c30: b8606820     	ldr	w0, [x1, x0]
  a17c34: b9400800     	ldr	w0, [x0, #0x8]
  a17c38: b9043fe0     	str	w0, [sp, #0x43c]
  a17c3c: b9443fe0     	ldr	w0, [sp, #0x43c]
  a17c40: b9402c00     	ldr	w0, [x0, #0x2c]
  a17c44: 7100001f     	cmp	w0, #0x0
  a17c48: 54000241     	b.ne	0xa17c90 <PlayerCmd_GetWeaponsListPrimaries(scr_entref_t)+0x1cc>
  a17c4c: d0007740     	adrp	x0, 0x1901000 <_GLOBAL_OFFSET_TABLE_+0x4a98>
  a17c50: b9419000     	ldr	w0, [x0, #0x190]
  a17c54: b9400000     	ldr	w0, [x0]
  a17c58: 12001c00     	and	w0, w0, #0xff
  a17c5c: 121c0000     	and	w0, w0, #0x10
  a17c60: 7100001f     	cmp	w0, #0x0
  a17c64: 540000a1     	b.ne	0xa17c78 <PlayerCmd_GetWeaponsListPrimaries(scr_entref_t)+0x1b4>
  a17c68: b9443fe0     	ldr	w0, [sp, #0x43c]
  a17c6c: 3958dc00     	ldrb	w0, [x0, #0x637]
  a17c70: 7100001f     	cmp	w0, #0x0
  a17c74: 540000e1     	b.ne	0xa17c90 <PlayerCmd_GetWeaponsListPrimaries(scr_entref_t)+0x1cc>
  a17c78: b9443fe0     	ldr	w0, [sp, #0x43c]
  a17c7c: b9402c00     	ldr	w0, [x0, #0x2c]
  a17c80: 7100141f     	cmp	w0, #0x5
  a17c84: 54000060     	b.eq	0xa17c90 <PlayerCmd_GetWeaponsListPrimaries(scr_entref_t)+0x1cc>
  a17c88: 52800020     	mov	w0, #0x1                // =1
  a17c8c: 14000002     	b	0xa17c94 <PlayerCmd_GetWeaponsListPrimaries(scr_entref_t)+0x1d0>
  a17c90: 52800000     	mov	w0, #0x0                // =0
  a17c94: 12000000     	and	w0, w0, #0x1
  a17c98: 7100001f     	cmp	w0, #0x0
  a17c9c: 54000300     	b.eq	0xa17cfc <PlayerCmd_GetWeaponsListPrimaries(scr_entref_t)+0x238>
  a17ca0: b94423e0     	ldr	w0, [sp, #0x420]
  a17ca4: 97e36bd0     	bl	0x2f2be4 <BG_IsDualWield(Weapon)>
  a17ca8: 3910afe0     	strb	w0, [sp, #0x42b]
  a17cac: 3950afe0     	ldrb	w0, [sp, #0x42b]
  a17cb0: 52000000     	eor	w0, w0, #0x1
  a17cb4: 12001c00     	and	w0, w0, #0xff
  a17cb8: 12000000     	and	w0, w0, #0x1
  a17cbc: 7100001f     	cmp	w0, #0x0
  a17cc0: 540000a1     	b.ne	0xa17cd4 <PlayerCmd_GetWeaponsListPrimaries(scr_entref_t)+0x210>
  a17cc4: b9443fe0     	ldr	w0, [sp, #0x43c]
  a17cc8: b9401800     	ldr	w0, [x0, #0x18]
  a17ccc: 7100041f     	cmp	w0, #0x1
  a17cd0: 54000160     	b.eq	0xa17cfc <PlayerCmd_GetWeaponsListPrimaries(scr_entref_t)+0x238>
  a17cd4: 910083e0     	add	x0, sp, #0x20
  a17cd8: 2a0003e1     	mov	w1, w0
  a17cdc: b94423e0     	ldr	w0, [sp, #0x420]
  a17ce0: 97e31219     	bl	0x2dc544 <BG_GetWeaponName(Weapon, char*)>
  a17ce4: b9042fe0     	str	w0, [sp, #0x42c]
  a17ce8: b9442fe1     	ldr	w1, [sp, #0x42c]
  a17cec: 52800000     	mov	w0, #0x0                // =0
  a17cf0: 97fc1f03     	bl	0x91f8fc <Scr_AddString(int, char*)>
  a17cf4: 52800000     	mov	w0, #0x0                // =0
  a17cf8: 97fc1ae6     	bl	0x91e890 <Scr_AddArray(int)>
  a17cfc: b94437e0     	ldr	w0, [sp, #0x434]
  a17d00: 11007000     	add	w0, w0, #0x1c
  a17d04: b90437e0     	str	w0, [sp, #0x434]
  a17d08: b94437e0     	ldr	w0, [sp, #0x434]
  a17d0c: 71068c1f     	cmp	w0, #0x1a3
  a17d10: 54fff62d     	b.le	0xa17bd4 <PlayerCmd_GetWeaponsListPrimaries(scr_entref_t)+0x110>
  a17d14: d503201f     	nop
  a17d18: a9407bfd     	ldp	x29, x30, [sp]
  a17d1c: 911103ff     	add	sp, sp, #0x440
  a17d20: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

00a176dc <PlayerCmd_getOffhandSecondaryClass(scr_entref_t)>:
  a176dc: a9bd7bfd     	stp	x29, x30, [sp, #-0x30]!
  a176e0: 910003fd     	mov	x29, sp
  a176e4: f9000fe0     	str	x0, [sp, #0x18]
  a176e8: 910063e0     	add	x0, sp, #0x18
  a176ec: 2a0003e0     	mov	w0, w0
  a176f0: b9400000     	ldr	w0, [x0]
  a176f4: 53107c00     	lsr	w0, w0, #16
  a176f8: 7100001f     	cmp	w0, #0x0
  a176fc: 54000541     	b.ne	0xa177a4 <PlayerCmd_getOffhandSecondaryClass(scr_entref_t)+0xc8>
  a17700: 910063e0     	add	x0, sp, #0x18
  a17704: 2a0003e0     	mov	w0, w0
  a17708: b9400000     	ldr	w0, [x0]
  a1770c: 12003c00     	and	w0, w0, #0xffff
  a17710: b90027e0     	str	w0, [sp, #0x24]
  a17714: b94027e1     	ldr	w1, [sp, #0x24]
  a17718: 52806380     	mov	w0, #0x31c              // =796
  a1771c: 1b007c21     	mul	w1, w1, w0
  a17720: 90007760     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  a17724: b947d400     	ldr	w0, [x0, #0x7d4]
  a17728: 0b000020     	add	w0, w1, w0
  a1772c: b9002be0     	str	w0, [sp, #0x28]
  a17730: 90007761     	adrp	x1, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  a17734: b947d421     	ldr	w1, [x1, #0x7d4]
  a17738: b94027e2     	ldr	w2, [sp, #0x24]
  a1773c: 52806380     	mov	w0, #0x31c              // =796
  a17740: 1b007c40     	mul	w0, w2, w0
  a17744: 11054000     	add	w0, w0, #0x150
  a17748: 93407c00     	sxtw	x0, w0
  a1774c: 8b000020     	add	x0, x1, x0
  a17750: b9400400     	ldr	w0, [x0, #0x4]
  a17754: f100001f     	cmp	x0, #0x0
  a17758: 54000421     	b.ne	0xa177dc <PlayerCmd_getOffhandSecondaryClass(scr_entref_t)+0x100>
  a1775c: b94027e1     	ldr	w1, [sp, #0x24]
  a17760: f0003e80     	adrp	x0, 0x11ea000 <NAN+0x440>
  a17764: 11136000     	add	w0, w0, #0x4d8
  a17768: 941339a0     	bl	0xee5de8 <va(char*, ...)>
  a1776c: b90023e0     	str	w0, [sp, #0x20]
  a17770: f0007720     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  a17774: b9478c00     	ldr	w0, [x0, #0x78c]
  a17778: 12800001     	mov	w1, #-0x1               // =-1
  a1777c: b9000c01     	str	w1, [x0, #0xc]
  a17780: b94023e1     	ldr	w1, [sp, #0x20]
  a17784: 52800000     	mov	w0, #0x0                // =0
  a17788: 97eb0e8f     	bl	0x4db1c4 <Scr_SetErrorMessage(int, char*)>
  a1778c: d0007760     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a17790: b94c0c00     	ldr	w0, [x0, #0xc0c]
  a17794: 3900581f     	strb	wzr, [x0, #0x16]
  a17798: 52800000     	mov	w0, #0x0                // =0
  a1779c: 97eada15     	bl	0x4cdff0 <Scr_ErrorInternal(int)>
  a177a0: 1400000f     	b	0xa177dc <PlayerCmd_getOffhandSecondaryClass(scr_entref_t)+0x100>
  a177a4: f0007720     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  a177a8: b9478c00     	ldr	w0, [x0, #0x78c]
  a177ac: 12800001     	mov	w1, #-0x1               // =-1
  a177b0: b9000c01     	str	w1, [x0, #0xc]
  a177b4: f0003e80     	adrp	x0, 0x11ea000 <NAN+0x440>
  a177b8: 1113e001     	add	w1, w0, #0x4f8
  a177bc: 52800000     	mov	w0, #0x0                // =0
  a177c0: 97eb0e81     	bl	0x4db1c4 <Scr_SetErrorMessage(int, char*)>
  a177c4: d0007760     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a177c8: b94c0c00     	ldr	w0, [x0, #0xc0c]
  a177cc: 3900581f     	strb	wzr, [x0, #0x16]
  a177d0: 52800000     	mov	w0, #0x0                // =0
  a177d4: 97eada07     	bl	0x4cdff0 <Scr_ErrorInternal(int)>
  a177d8: b9002bff     	str	wzr, [sp, #0x28]
  a177dc: d0007760     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a177e0: b9461400     	ldr	w0, [x0, #0x614]
  a177e4: 7942e400     	ldrh	w0, [x0, #0x172]
  a177e8: 79005fe0     	strh	w0, [sp, #0x2e]
  a177ec: b9402be0     	ldr	w0, [sp, #0x28]
  a177f0: b9415400     	ldr	w0, [x0, #0x154]
  a177f4: b941a800     	ldr	w0, [x0, #0x1a8]
  a177f8: 7100041f     	cmp	w0, #0x1
  a177fc: 540000a0     	b.eq	0xa17810 <PlayerCmd_getOffhandSecondaryClass(scr_entref_t)+0x134>
  a17800: d0007760     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a17804: b9461400     	ldr	w0, [x0, #0x614]
  a17808: 7942e800     	ldrh	w0, [x0, #0x174]
  a1780c: 79005fe0     	strh	w0, [sp, #0x2e]
  a17810: 79405fe0     	ldrh	w0, [sp, #0x2e]
  a17814: 2a0003e1     	mov	w1, w0
  a17818: 52800000     	mov	w0, #0x0                // =0
  a1781c: 97fc1d42     	bl	0x91ed24 <Scr_AddConstString(int, unsigned int)>
  a17820: d503201f     	nop
  a17824: a8c37bfd     	ldp	x29, x30, [sp], #0x30
  a17828: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

00a1a2c4 <PlayerCmd_setOffhandSecondaryClass(scr_entref_t)>:
  a1a2c4: a9bc7bfd     	stp	x29, x30, [sp, #-0x40]!
  a1a2c8: 910003fd     	mov	x29, sp
  a1a2cc: f9000fe0     	str	x0, [sp, #0x18]
  a1a2d0: 910063e0     	add	x0, sp, #0x18
  a1a2d4: 2a0003e0     	mov	w0, w0
  a1a2d8: b9400000     	ldr	w0, [x0]
  a1a2dc: 53107c00     	lsr	w0, w0, #16
  a1a2e0: 7100001f     	cmp	w0, #0x0
  a1a2e4: 54000541     	b.ne	0xa1a38c <PlayerCmd_setOffhandSecondaryClass(scr_entref_t)+0xc8>
  a1a2e8: 910063e0     	add	x0, sp, #0x18
  a1a2ec: 2a0003e0     	mov	w0, w0
  a1a2f0: b9400000     	ldr	w0, [x0]
  a1a2f4: 12003c00     	and	w0, w0, #0xffff
  a1a2f8: b90037e0     	str	w0, [sp, #0x34]
  a1a2fc: b94037e1     	ldr	w1, [sp, #0x34]
  a1a300: 52806380     	mov	w0, #0x31c              // =796
  a1a304: 1b007c21     	mul	w1, w1, w0
  a1a308: b0007740     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  a1a30c: b947d400     	ldr	w0, [x0, #0x7d4]
  a1a310: 0b000020     	add	w0, w1, w0
  a1a314: b9003be0     	str	w0, [sp, #0x38]
  a1a318: b0007741     	adrp	x1, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  a1a31c: b947d421     	ldr	w1, [x1, #0x7d4]
  a1a320: b94037e2     	ldr	w2, [sp, #0x34]
  a1a324: 52806380     	mov	w0, #0x31c              // =796
  a1a328: 1b007c40     	mul	w0, w2, w0
  a1a32c: 11054000     	add	w0, w0, #0x150
  a1a330: 93407c00     	sxtw	x0, w0
  a1a334: 8b000020     	add	x0, x1, x0
  a1a338: b9400400     	ldr	w0, [x0, #0x4]
  a1a33c: f100001f     	cmp	x0, #0x0
  a1a340: 54000421     	b.ne	0xa1a3c4 <PlayerCmd_setOffhandSecondaryClass(scr_entref_t)+0x100>
  a1a344: b94037e1     	ldr	w1, [sp, #0x34]
  a1a348: 90003e80     	adrp	x0, 0x11ea000 <NAN+0x440>
  a1a34c: 11136000     	add	w0, w0, #0x4d8
  a1a350: 94132ea6     	bl	0xee5de8 <va(char*, ...)>
  a1a354: b9003fe0     	str	w0, [sp, #0x3c]
  a1a358: 90007720     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  a1a35c: b9478c00     	ldr	w0, [x0, #0x78c]
  a1a360: 12800001     	mov	w1, #-0x1               // =-1
  a1a364: b9000c01     	str	w1, [x0, #0xc]
  a1a368: b9403fe1     	ldr	w1, [sp, #0x3c]
  a1a36c: 52800000     	mov	w0, #0x0                // =0
  a1a370: 97eb0395     	bl	0x4db1c4 <Scr_SetErrorMessage(int, char*)>
  a1a374: f0007740     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a1a378: b94c0c00     	ldr	w0, [x0, #0xc0c]
  a1a37c: 3900581f     	strb	wzr, [x0, #0x16]
  a1a380: 52800000     	mov	w0, #0x0                // =0
  a1a384: 97eacf1b     	bl	0x4cdff0 <Scr_ErrorInternal(int)>
  a1a388: 1400000f     	b	0xa1a3c4 <PlayerCmd_setOffhandSecondaryClass(scr_entref_t)+0x100>
  a1a38c: 90007720     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  a1a390: b9478c00     	ldr	w0, [x0, #0x78c]
  a1a394: 12800001     	mov	w1, #-0x1               // =-1
  a1a398: b9000c01     	str	w1, [x0, #0xc]
  a1a39c: 90003e80     	adrp	x0, 0x11ea000 <NAN+0x440>
  a1a3a0: 1113e001     	add	w1, w0, #0x4f8
  a1a3a4: 52800000     	mov	w0, #0x0                // =0
  a1a3a8: 97eb0387     	bl	0x4db1c4 <Scr_SetErrorMessage(int, char*)>
  a1a3ac: f0007740     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a1a3b0: b94c0c00     	ldr	w0, [x0, #0xc0c]
  a1a3b4: 3900581f     	strb	wzr, [x0, #0x16]
  a1a3b8: 52800000     	mov	w0, #0x0                // =0
  a1a3bc: 97eacf0d     	bl	0x4cdff0 <Scr_ErrorInternal(int)>
  a1a3c0: b9003bff     	str	wzr, [sp, #0x38]
  a1a3c4: 52800001     	mov	w1, #0x0                // =0
  a1a3c8: 52800000     	mov	w0, #0x0                // =0
  a1a3cc: 97fc1dbb     	bl	0x921ab8 <Scr_GetConstString(int, unsigned int)>
  a1a3d0: b90037e0     	str	w0, [sp, #0x34]
  a1a3d4: b94037e0     	ldr	w0, [sp, #0x34]
  a1a3d8: 7100001f     	cmp	w0, #0x0
  a1a3dc: 54000061     	b.ne	0xa1a3e8 <PlayerCmd_setOffhandSecondaryClass(scr_entref_t)+0x124>
  a1a3e0: b9003fff     	str	wzr, [sp, #0x3c]
  a1a3e4: 1400000d     	b	0xa1a418 <PlayerCmd_setOffhandSecondaryClass(scr_entref_t)+0x154>
  a1a3e8: b0007740     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  a1a3ec: b945d800     	ldr	w0, [x0, #0x5d8]
  a1a3f0: b9400002     	ldr	w2, [x0]
  a1a3f4: b94037e1     	ldr	w1, [sp, #0x34]
  a1a3f8: 2a0103e0     	mov	w0, w1
  a1a3fc: 531f7800     	lsl	w0, w0, #1
  a1a400: 0b010000     	add	w0, w0, w1
  a1a404: 531d7000     	lsl	w0, w0, #3
  a1a408: 11001000     	add	w0, w0, #0x4
  a1a40c: 2a0203e1     	mov	w1, w2
  a1a410: 0b010000     	add	w0, w0, w1
  a1a414: b9003fe0     	str	w0, [sp, #0x3c]
  a1a418: b9403fe0     	ldr	w0, [sp, #0x3c]
  a1a41c: 97e3349a     	bl	0x2e7684 <BG_FindWeaponForName(char*)>
  a1a420: b9002be0     	str	w0, [sp, #0x28]
  a1a424: b9402be0     	ldr	w0, [sp, #0x28]
  a1a428: 12001c00     	and	w0, w0, #0xff
  a1a42c: b0007761     	adrp	x1, 0x1907000 <_GLOBAL_OFFSET_TABLE_+0xaa98>
  a1a430: b94e3c21     	ldr	w1, [x1, #0xe3c]
  a1a434: 531e7400     	lsl	w0, w0, #2
  a1a438: 93407c00     	sxtw	x0, w0
  a1a43c: b8606820     	ldr	w0, [x1, x0]
  a1a440: b9400800     	ldr	w0, [x0, #0x8]
  a1a444: b9406400     	ldr	w0, [x0, #0x64]
  a1a448: 7100081f     	cmp	w0, #0x2
  a1a44c: 54000461     	b.ne	0xa1a4d8 <PlayerCmd_setOffhandSecondaryClass(scr_entref_t)+0x214>
  a1a450: b9402be0     	ldr	w0, [sp, #0x28]
  a1a454: 12001c00     	and	w0, w0, #0xff
  a1a458: b0007761     	adrp	x1, 0x1907000 <_GLOBAL_OFFSET_TABLE_+0xaa98>
  a1a45c: b94e3c21     	ldr	w1, [x1, #0xe3c]
  a1a460: 531e7400     	lsl	w0, w0, #2
  a1a464: 93407c00     	sxtw	x0, w0
  a1a468: b8606820     	ldr	w0, [x1, x0]
  a1a46c: b9400800     	ldr	w0, [x0, #0x8]
  a1a470: b9406000     	ldr	w0, [x0, #0x60]
  a1a474: b90033e0     	str	w0, [sp, #0x30]
  a1a478: b94033e0     	ldr	w0, [sp, #0x30]
  a1a47c: 7100081f     	cmp	w0, #0x2
  a1a480: 54000260     	b.eq	0xa1a4cc <PlayerCmd_setOffhandSecondaryClass(scr_entref_t)+0x208>
  a1a484: b94033e0     	ldr	w0, [sp, #0x30]
  a1a488: 71000c1f     	cmp	w0, #0x3
  a1a48c: 54000160     	b.eq	0xa1a4b8 <PlayerCmd_setOffhandSecondaryClass(scr_entref_t)+0x1f4>
  a1a490: 90003e80     	adrp	x0, 0x11ea000 <NAN+0x440>
  a1a494: 111e0001     	add	w1, w0, #0x780
  a1a498: 52800000     	mov	w0, #0x0                // =0
  a1a49c: 97eb034a     	bl	0x4db1c4 <Scr_SetErrorMessage(int, char*)>
  a1a4a0: f0007740     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a1a4a4: b94c0c00     	ldr	w0, [x0, #0xc0c]
  a1a4a8: 3900581f     	strb	wzr, [x0, #0x16]
  a1a4ac: 52800000     	mov	w0, #0x0                // =0
  a1a4b0: 97eaced0     	bl	0x4cdff0 <Scr_ErrorInternal(int)>
  a1a4b4: 1400000a     	b	0xa1a4dc <PlayerCmd_setOffhandSecondaryClass(scr_entref_t)+0x218>
  a1a4b8: b9403be0     	ldr	w0, [sp, #0x38]
  a1a4bc: b9415400     	ldr	w0, [x0, #0x154]
  a1a4c0: 52800021     	mov	w1, #0x1                // =1
  a1a4c4: b901a801     	str	w1, [x0, #0x1a8]
  a1a4c8: 14000005     	b	0xa1a4dc <PlayerCmd_setOffhandSecondaryClass(scr_entref_t)+0x218>
  a1a4cc: b9403be0     	ldr	w0, [sp, #0x38]
  a1a4d0: b9415400     	ldr	w0, [x0, #0x154]
  a1a4d4: b901a81f     	str	wzr, [x0, #0x1a8]
  a1a4d8: d503201f     	nop
  a1a4dc: a8c47bfd     	ldp	x29, x30, [sp], #0x40
  a1a4e0: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

0074d808 <GamerProfile_SetVariableFromString_Internal(char*, unsigned int, int, char*)>:
  74d808: a9ba7bfd     	stp	x29, x30, [sp, #-0x60]!
  74d80c: 910003fd     	mov	x29, sp
  74d810: b9001fe0     	str	w0, [sp, #0x1c]
  74d814: b9001be1     	str	w1, [sp, #0x18]
  74d818: b90017e2     	str	w2, [sp, #0x14]
  74d81c: b90013e3     	str	w3, [sp, #0x10]
  74d820: b94017e0     	ldr	w0, [sp, #0x14]
  74d824: b9005fe0     	str	w0, [sp, #0x5c]
  74d828: b9401be0     	ldr	w0, [sp, #0x18]
  74d82c: b9005be0     	str	w0, [sp, #0x58]
  74d830: b9401be2     	ldr	w2, [sp, #0x18]
  74d834: f0008d61     	adrp	x1, 0x18fc000 <LUI_UIElementMethods_S7INIT_fallback+0x3e8>
  74d838: b946d421     	ldr	w1, [x1, #0x6d4]
  74d83c: 5280fa60     	mov	w0, #0x7d3              // =2003
  74d840: 1b007c40     	mul	w0, w2, w0
  74d844: 111f4000     	add	w0, w0, #0x7d0
  74d848: 93407c00     	sxtw	x0, w0
  74d84c: 38606820     	ldrb	w0, [x1, x0]
  74d850: 7100001f     	cmp	w0, #0x0
  74d854: 54000c00     	b.eq	0x74d9d4 <GamerProfile_SetVariableFromString_Internal(char*, unsigned int, int, char*)+0x1cc>
  74d858: 910063e0     	add	x0, sp, #0x18
  74d85c: b90057e0     	str	w0, [sp, #0x54]
  74d860: b9401fe0     	ldr	w0, [sp, #0x1c]
  74d864: 940dfc7d     	bl	0xacca58 <GamerProfile_GetSettingByName(char*)>
  74d868: b90053e0     	str	w0, [sp, #0x50]
  74d86c: 9100a3e0     	add	x0, sp, #0x28
  74d870: b94057e3     	ldr	w3, [sp, #0x54]
  74d874: 2a0003e2     	mov	w2, w0
  74d878: b9405be1     	ldr	w1, [sp, #0x58]
  74d87c: b94053e0     	ldr	w0, [sp, #0x50]
  74d880: 97fffd5d     	bl	0x74cdf4 <GamerProfile_LookupKey(unsigned int, unsigned int, ddlState_t*, unsigned char**)>
  74d884: 39013fe0     	strb	w0, [sp, #0x4f]
  74d888: 39413fe0     	ldrb	w0, [sp, #0x4f]
  74d88c: 12000000     	and	w0, w0, #0x1
  74d890: 7100001f     	cmp	w0, #0x0
  74d894: 54000a00     	b.eq	0x74d9d4 <GamerProfile_SetVariableFromString_Internal(char*, unsigned int, int, char*)+0x1cc>
  74d898: b9405fe0     	ldr	w0, [sp, #0x5c]
  74d89c: 3100041f     	cmn	w0, #0x1
  74d8a0: 54000240     	b.eq	0x74d8e8 <GamerProfile_SetVariableFromString_Internal(char*, unsigned int, int, char*)+0xe0>
  74d8a4: b94033e0     	ldr	w0, [sp, #0x30]
  74d8a8: f100001f     	cmp	x0, #0x0
  74d8ac: 54000061     	b.ne	0x74d8b8 <GamerProfile_SetVariableFromString_Internal(char*, unsigned int, int, char*)+0xb0>
  74d8b0: 52800000     	mov	w0, #0x0                // =0
  74d8b4: 14000049     	b	0x74d9d8 <GamerProfile_SetVariableFromString_Internal(char*, unsigned int, int, char*)+0x1d0>
  74d8b8: b9405fe0     	ldr	w0, [sp, #0x5c]
  74d8bc: b9002fe0     	str	w0, [sp, #0x2c]
  74d8c0: b9402be1     	ldr	w1, [sp, #0x28]
  74d8c4: b94033e0     	ldr	w0, [sp, #0x30]
  74d8c8: b9400402     	ldr	w2, [x0, #0x4]
  74d8cc: b94033e0     	ldr	w0, [sp, #0x30]
  74d8d0: b9402000     	ldr	w0, [x0, #0x20]
  74d8d4: 1ac00c42     	sdiv	w2, w2, w0
  74d8d8: b9405fe0     	ldr	w0, [sp, #0x5c]
  74d8dc: 1b007c40     	mul	w0, w2, w0
  74d8e0: 0b000020     	add	w0, w1, w0
  74d8e4: b9002be0     	str	w0, [sp, #0x28]
  74d8e8: b94033e0     	ldr	w0, [sp, #0x30]
  74d8ec: b9400c00     	ldr	w0, [x0, #0xc]
  74d8f0: 7100141f     	cmp	w0, #0x5
  74d8f4: 540002a1     	b.ne	0x74d948 <GamerProfile_SetVariableFromString_Internal(char*, unsigned int, int, char*)+0x140>
  74d8f8: b94013e0     	ldr	w0, [sp, #0x10]
  74d8fc: 941266a9     	bl	0xbe73a0 <atof(char*)>
  74d900: fd0023e0     	str	d0, [sp, #0x40]
  74d904: fd4023ff     	ldr	d31, [sp, #0x40]
  74d908: 1e6243ff     	fcvt	s31, d31
  74d90c: b9401be0     	ldr	w0, [sp, #0x18]
  74d910: 2a0003e1     	mov	w1, w0
  74d914: 9100a3e0     	add	x0, sp, #0x28
  74d918: 2a0103e2     	mov	w2, w1
  74d91c: 1e2043e0     	fmov	s0, s31
  74d920: 2a0003e1     	mov	w1, w0
  74d924: b9405be0     	ldr	w0, [sp, #0x58]
  74d928: 97fffe8e     	bl	0x74d360 <GamerProfile_SetFloat_Internal(unsigned int, ddlState_t*, float, unsigned char*)>
  74d92c: 39013fe0     	strb	w0, [sp, #0x4f]
  74d930: 39413fe0     	ldrb	w0, [sp, #0x4f]
  74d934: 12000000     	and	w0, w0, #0x1
  74d938: 7100001f     	cmp	w0, #0x0
  74d93c: 540004c0     	b.eq	0x74d9d4 <GamerProfile_SetVariableFromString_Internal(char*, unsigned int, int, char*)+0x1cc>
  74d940: 52800020     	mov	w0, #0x1                // =1
  74d944: 14000025     	b	0x74d9d8 <GamerProfile_SetVariableFromString_Internal(char*, unsigned int, int, char*)+0x1d0>
  74d948: b94033e0     	ldr	w0, [sp, #0x30]
  74d94c: b9400c00     	ldr	w0, [x0, #0xc]
  74d950: 71001c1f     	cmp	w0, #0x7
  74d954: 540001c1     	b.ne	0x74d98c <GamerProfile_SetVariableFromString_Internal(char*, unsigned int, int, char*)+0x184>
  74d958: b9401be0     	ldr	w0, [sp, #0x18]
  74d95c: 2a0003e1     	mov	w1, w0
  74d960: 9100a3e0     	add	x0, sp, #0x28
  74d964: 2a0103e2     	mov	w2, w1
  74d968: b94013e1     	ldr	w1, [sp, #0x10]
  74d96c: 97ffff2c     	bl	0x74d61c <GamerProfile_SetString_Internal(ddlState_t*, char*, unsigned char*)>
  74d970: 39013fe0     	strb	w0, [sp, #0x4f]
  74d974: 39413fe0     	ldrb	w0, [sp, #0x4f]
  74d978: 12000000     	and	w0, w0, #0x1
  74d97c: 7100001f     	cmp	w0, #0x0
  74d980: 540002a0     	b.eq	0x74d9d4 <GamerProfile_SetVariableFromString_Internal(char*, unsigned int, int, char*)+0x1cc>
  74d984: 52800020     	mov	w0, #0x1                // =1
  74d988: 14000014     	b	0x74d9d8 <GamerProfile_SetVariableFromString_Internal(char*, unsigned int, int, char*)+0x1d0>
  74d98c: b9401be0     	ldr	w0, [sp, #0x18]
  74d990: b9004be0     	str	w0, [sp, #0x48]
  74d994: b94013e0     	ldr	w0, [sp, #0x10]
  74d998: 941266bd     	bl	0xbe748c <atoi(char*)>
  74d99c: b9005fe0     	str	w0, [sp, #0x5c]
  74d9a0: 9100a3e0     	add	x0, sp, #0x28
  74d9a4: b9404be3     	ldr	w3, [sp, #0x48]
  74d9a8: b9405fe2     	ldr	w2, [sp, #0x5c]
  74d9ac: 2a0003e1     	mov	w1, w0
  74d9b0: b9405be0     	ldr	w0, [sp, #0x58]
  74d9b4: 97fffec5     	bl	0x74d4c8 <GamerProfile_SetInt_Internal(unsigned int, ddlState_t*, int, unsigned char*)>
  74d9b8: 39013fe0     	strb	w0, [sp, #0x4f]
  74d9bc: 39413fe0     	ldrb	w0, [sp, #0x4f]
  74d9c0: 12000000     	and	w0, w0, #0x1
  74d9c4: 7100001f     	cmp	w0, #0x0
  74d9c8: 54000060     	b.eq	0x74d9d4 <GamerProfile_SetVariableFromString_Internal(char*, unsigned int, int, char*)+0x1cc>
  74d9cc: 52800020     	mov	w0, #0x1                // =1
  74d9d0: 14000002     	b	0x74d9d8 <GamerProfile_SetVariableFromString_Internal(char*, unsigned int, int, char*)+0x1d0>
  74d9d4: 52800000     	mov	w0, #0x0                // =0
  74d9d8: a8c67bfd     	ldp	x29, x30, [sp], #0x60
  74d9dc: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

009a6b34 <Dvar_Init()>:
  9a6b34: a9b47bfd     	stp	x29, x30, [sp, #-0xc0]!
  9a6b38: 910003fd     	mov	x29, sp
  9a6b3c: f9000bf3     	str	x19, [sp, #0x10]
  9a6b40: d0007ae0     	adrp	x0, 0x1904000 <_GLOBAL_OFFSET_TABLE_+0x7a98>
  9a6b44: b9435000     	ldr	w0, [x0, #0x350]
  9a6b48: 52800021     	mov	w1, #0x1                // =1
  9a6b4c: 39000001     	strb	w1, [x0]
  9a6b50: d0007ae0     	adrp	x0, 0x1904000 <_GLOBAL_OFFSET_TABLE_+0x7a98>
  9a6b54: b9476c00     	ldr	w0, [x0, #0x76c]
  9a6b58: b900001f     	str	wzr, [x0]
  9a6b5c: b00041c0     	adrp	x0, 0x11df000 <NAN+0x490>
  9a6b60: 11300003     	add	w3, w0, #0xc00
  9a6b64: 52880002     	mov	w2, #0x4000             // =16384
  9a6b68: 72a00102     	movk	w2, #0x8, lsl #16
  9a6b6c: 52800001     	mov	w1, #0x0                // =0
  9a6b70: b00041c0     	adrp	x0, 0x11df000 <NAN+0x490>
  9a6b74: 1130c000     	add	w0, w0, #0xc30
  9a6b78: 97fff77a     	bl	0x9a4960 <_Dvar_RegisterBool(char*, bool, unsigned int, char*)>
  9a6b7c: 2a0003e1     	mov	w1, w0
  9a6b80: d0007ae0     	adrp	x0, 0x1904000 <_GLOBAL_OFFSET_TABLE_+0x7a98>
  9a6b84: b94cec00     	ldr	w0, [x0, #0xcec]
  9a6b88: b9000001     	str	w1, [x0]
  9a6b8c: b00041c0     	adrp	x0, 0x11df000 <NAN+0x490>
  9a6b90: 11310003     	add	w3, w0, #0xc40
  9a6b94: 52880002     	mov	w2, #0x4000             // =16384
  9a6b98: 72a00102     	movk	w2, #0x8, lsl #16
  9a6b9c: 52800021     	mov	w1, #0x1                // =1
  9a6ba0: b00041c0     	adrp	x0, 0x11df000 <NAN+0x490>
  9a6ba4: 11312000     	add	w0, w0, #0xc48
  9a6ba8: 97fff76e     	bl	0x9a4960 <_Dvar_RegisterBool(char*, bool, unsigned int, char*)>
  9a6bac: 2a0003e1     	mov	w1, w0
  9a6bb0: f0007ae0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  9a6bb4: b94b2000     	ldr	w0, [x0, #0xb20]
  9a6bb8: b9000001     	str	w1, [x0]
  9a6bbc: b00041c0     	adrp	x0, 0x11df000 <NAN+0x490>
  9a6bc0: 11314003     	add	w3, w0, #0xc50
  9a6bc4: 52880002     	mov	w2, #0x4000             // =16384
  9a6bc8: 72a00102     	movk	w2, #0x8, lsl #16
  9a6bcc: 52800021     	mov	w1, #0x1                // =1
  9a6bd0: b00041c0     	adrp	x0, 0x11df000 <NAN+0x490>
  9a6bd4: 1131e000     	add	w0, w0, #0xc78
  9a6bd8: 97fff762     	bl	0x9a4960 <_Dvar_RegisterBool(char*, bool, unsigned int, char*)>
  9a6bdc: 2a0003e1     	mov	w1, w0
  9a6be0: f0007ac0     	adrp	x0, 0x1901000 <_GLOBAL_OFFSET_TABLE_+0x4a98>
  9a6be4: b94da000     	ldr	w0, [x0, #0xda0]
  9a6be8: b9000001     	str	w1, [x0]
  9a6bec: b00041c0     	adrp	x0, 0x11df000 <NAN+0x490>
  9a6bf0: 11322003     	add	w3, w0, #0xc88
  9a6bf4: 52880002     	mov	w2, #0x4000             // =16384
  9a6bf8: 72a00102     	movk	w2, #0x8, lsl #16
  9a6bfc: 52800021     	mov	w1, #0x1                // =1
  9a6c00: b00041c0     	adrp	x0, 0x11df000 <NAN+0x490>
  9a6c04: 1132a000     	add	w0, w0, #0xca8
  9a6c08: 97fff756     	bl	0x9a4960 <_Dvar_RegisterBool(char*, bool, unsigned int, char*)>
  9a6c0c: 2a0003e1     	mov	w1, w0
  9a6c10: 90007ac0     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  9a6c14: b9474800     	ldr	w0, [x0, #0x748]
  9a6c18: b9000001     	str	w1, [x0]
  9a6c1c: b00041c0     	adrp	x0, 0x11df000 <NAN+0x490>
  9a6c20: 11330003     	add	w3, w0, #0xcc0
  9a6c24: 52880002     	mov	w2, #0x4000             // =16384
  9a6c28: 72a00102     	movk	w2, #0x8, lsl #16
  9a6c2c: 52800021     	mov	w1, #0x1                // =1
  9a6c30: b00041c0     	adrp	x0, 0x11df000 <NAN+0x490>
  9a6c34: 11336000     	add	w0, w0, #0xcd8
  9a6c38: 97fff74a     	bl	0x9a4960 <_Dvar_RegisterBool(char*, bool, unsigned int, char*)>
  9a6c3c: 2a0003e1     	mov	w1, w0
  9a6c40: f0007ae0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  9a6c44: b941ec00     	ldr	w0, [x0, #0x1ec]
  9a6c48: b9000001     	str	w1, [x0]
  9a6c4c: f9405fe0     	ldr	x0, [sp, #0xb8]
  9a6c50: b900b7e0     	str	w0, [sp, #0xb4]
  9a6c54: f9405fe0     	ldr	x0, [sp, #0xb8]
  9a6c58: d360fc00     	lsr	x0, x0, #32
  9a6c5c: b900b3e0     	str	w0, [sp, #0xb0]
  9a6c60: f94057e0     	ldr	x0, [sp, #0xa8]
  9a6c64: b900a7e0     	str	w0, [sp, #0xa4]
  9a6c68: f94057e0     	ldr	x0, [sp, #0xa8]
  9a6c6c: d360fc00     	lsr	x0, x0, #32
  9a6c70: b900a3e0     	str	w0, [sp, #0xa0]
  9a6c74: 9101e3e0     	add	x0, sp, #0x78
  9a6c78: 11001000     	add	w0, w0, #0x4
  9a6c7c: 2a0003e0     	mov	w0, w0
  9a6c80: b9409fe1     	ldr	w1, [sp, #0x9c]
  9a6c84: b9000001     	str	w1, [x0]
  9a6c88: d0007ac0     	adrp	x0, 0x1900000 <_GLOBAL_OFFSET_TABLE_+0x3a98>
  9a6c8c: b9431400     	ldr	w0, [x0, #0x314]
  9a6c90: bd40001f     	ldr	s31, [x0]
  9a6c94: bd007bff     	str	s31, [sp, #0x78]
  9a6c98: 9101e3e0     	add	x0, sp, #0x78
  9a6c9c: 11002000     	add	w0, w0, #0x8
  9a6ca0: 2a0003e0     	mov	w0, w0
  9a6ca4: b940a7e1     	ldr	w1, [sp, #0xa4]
  9a6ca8: b9000001     	str	w1, [x0]
  9a6cac: 9101e3e0     	add	x0, sp, #0x78
  9a6cb0: 11003000     	add	w0, w0, #0xc
  9a6cb4: 2a0003e0     	mov	w0, w0
  9a6cb8: b940a3e1     	ldr	w1, [sp, #0xa0]
  9a6cbc: b9000001     	str	w1, [x0]
  9a6cc0: b0007ae0     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  9a6cc4: b9483c00     	ldr	w0, [x0, #0x83c]
  9a6cc8: bd40001f     	ldr	s31, [x0]
  9a6ccc: bd004fff     	str	s31, [sp, #0x4c]
  9a6cd0: d0007ac0     	adrp	x0, 0x1900000 <_GLOBAL_OFFSET_TABLE_+0x3a98>
  9a6cd4: b9431400     	ldr	w0, [x0, #0x314]
  9a6cd8: bd40001f     	ldr	s31, [x0]
  9a6cdc: bd004bff     	str	s31, [sp, #0x48]
  9a6ce0: 910123e0     	add	x0, sp, #0x48
  9a6ce4: 11002000     	add	w0, w0, #0x8
  9a6ce8: 2a0003e0     	mov	w0, w0
  9a6cec: b940b7e1     	ldr	w1, [sp, #0xb4]
  9a6cf0: b9000001     	str	w1, [x0]
  9a6cf4: 910123e0     	add	x0, sp, #0x48
  9a6cf8: 11002000     	add	w0, w0, #0x8
  9a6cfc: 11001000     	add	w0, w0, #0x4
  9a6d00: 2a0003e0     	mov	w0, w0
  9a6d04: b940b3e1     	ldr	w1, [sp, #0xb0]
  9a6d08: b9000001     	str	w1, [x0]
  9a6d0c: b00041c0     	adrp	x0, 0x11df000 <NAN+0x490>
  9a6d10: 1133a007     	add	w7, w0, #0xce8
  9a6d14: a9449be5     	ldp	x5, x6, [sp, #0x48]
  9a6d18: a94793e3     	ldp	x3, x4, [sp, #0x78]
  9a6d1c: 52880002     	mov	w2, #0x4000             // =16384
  9a6d20: 72a00102     	movk	w2, #0x8, lsl #16
  9a6d24: 52800041     	mov	w1, #0x2                // =2
  9a6d28: b00041c0     	adrp	x0, 0x11df000 <NAN+0x490>
  9a6d2c: 11346000     	add	w0, w0, #0xd18
  9a6d30: 97dfcdb2     	bl	0x19a3f8 <dvar_t* Dvar_RegisterVariant<char const*, dvarType_t__enumerators, int, DvarValue, DvarLimits, char const*>(char const*, dvarType_t__enumerators, int, DvarValue, DvarLimits, char const*)>
  9a6d34: 2a0003e1     	mov	w1, w0
  9a6d38: 90007ac0     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  9a6d3c: b9440c00     	ldr	w0, [x0, #0x40c]
  9a6d40: b9000001     	str	w1, [x0]
  9a6d44: 9101a3e0     	add	x0, sp, #0x68
  9a6d48: 11001000     	add	w0, w0, #0x4
  9a6d4c: 2a0003e0     	mov	w0, w0
  9a6d50: b9409fe1     	ldr	w1, [sp, #0x9c]
  9a6d54: b9000001     	str	w1, [x0]
  9a6d58: 90007b00     	adrp	x0, 0x1906000 <_GLOBAL_OFFSET_TABLE_+0x9a98>
  9a6d5c: b94a9000     	ldr	w0, [x0, #0xa90]
  9a6d60: bd40001f     	ldr	s31, [x0]
  9a6d64: bd006bff     	str	s31, [sp, #0x68]
  9a6d68: 9101a3e0     	add	x0, sp, #0x68
  9a6d6c: 11002000     	add	w0, w0, #0x8
  9a6d70: 2a0003e0     	mov	w0, w0
  9a6d74: b940a7e1     	ldr	w1, [sp, #0xa4]
  9a6d78: b9000001     	str	w1, [x0]
  9a6d7c: 9101a3e0     	add	x0, sp, #0x68
  9a6d80: 11003000     	add	w0, w0, #0xc
  9a6d84: 2a0003e0     	mov	w0, w0
  9a6d88: b940a3e1     	ldr	w1, [sp, #0xa0]
  9a6d8c: b9000001     	str	w1, [x0]
  9a6d90: f0007ae0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  9a6d94: b9463400     	ldr	w0, [x0, #0x634]
  9a6d98: 97e449e4     	bl	0x2b9528 <char** ghidra_bitcast<char**, float>(float const&)>
  9a6d9c: 2a0003e0     	mov	w0, w0
  9a6da0: b9003fe0     	str	w0, [sp, #0x3c]
  9a6da4: d0007ae0     	adrp	x0, 0x1904000 <_GLOBAL_OFFSET_TABLE_+0x7a98>
  9a6da8: b9484000     	ldr	w0, [x0, #0x840]
  9a6dac: bd40001f     	ldr	s31, [x0]
  9a6db0: bd003bff     	str	s31, [sp, #0x38]
  9a6db4: 9100e3e0     	add	x0, sp, #0x38
  9a6db8: 11002000     	add	w0, w0, #0x8
  9a6dbc: 2a0003e0     	mov	w0, w0
  9a6dc0: b940b7e1     	ldr	w1, [sp, #0xb4]
  9a6dc4: b9000001     	str	w1, [x0]
  9a6dc8: 9100e3e0     	add	x0, sp, #0x38
  9a6dcc: 11002000     	add	w0, w0, #0x8
  9a6dd0: 11001000     	add	w0, w0, #0x4
  9a6dd4: 2a0003e0     	mov	w0, w0
  9a6dd8: b940b3e1     	ldr	w1, [sp, #0xb0]
  9a6ddc: b9000001     	str	w1, [x0]
  9a6de0: b00041c0     	adrp	x0, 0x11df000 <NAN+0x490>
  9a6de4: 1134a007     	add	w7, w0, #0xd28
  9a6de8: a9439be5     	ldp	x5, x6, [sp, #0x38]
  9a6dec: a94693e3     	ldp	x3, x4, [sp, #0x68]
  9a6df0: 52880002     	mov	w2, #0x4000             // =16384
  9a6df4: 72a00102     	movk	w2, #0x8, lsl #16
  9a6df8: 52800041     	mov	w1, #0x2                // =2
  9a6dfc: b00041c0     	adrp	x0, 0x11df000 <NAN+0x490>
  9a6e00: 11358000     	add	w0, w0, #0xd60
  9a6e04: 97dfcd7d     	bl	0x19a3f8 <dvar_t* Dvar_RegisterVariant<char const*, dvarType_t__enumerators, int, DvarValue, DvarLimits, char const*>(char const*, dvarType_t__enumerators, int, DvarValue, DvarLimits, char const*)>
  9a6e08: 2a0003e1     	mov	w1, w0
  9a6e0c: b0007ae0     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  9a6e10: b9404800     	ldr	w0, [x0, #0x48]
  9a6e14: b9000001     	str	w1, [x0]
  9a6e18: 910163e0     	add	x0, sp, #0x58
  9a6e1c: 11001000     	add	w0, w0, #0x4
  9a6e20: 2a0003e0     	mov	w0, w0
  9a6e24: b9409fe1     	ldr	w1, [sp, #0x9c]
  9a6e28: b9000001     	str	w1, [x0]
  9a6e2c: 90007ac0     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  9a6e30: b94b1400     	ldr	w0, [x0, #0xb14]
  9a6e34: bd40001f     	ldr	s31, [x0]
  9a6e38: bd005bff     	str	s31, [sp, #0x58]
  9a6e3c: 910163e0     	add	x0, sp, #0x58
  9a6e40: 11002000     	add	w0, w0, #0x8
  9a6e44: 2a0003e0     	mov	w0, w0
  9a6e48: b940a7e1     	ldr	w1, [sp, #0xa4]
  9a6e4c: b9000001     	str	w1, [x0]
  9a6e50: 910163e0     	add	x0, sp, #0x58
  9a6e54: 11003000     	add	w0, w0, #0xc
  9a6e58: 2a0003e0     	mov	w0, w0
  9a6e5c: b940a3e1     	ldr	w1, [sp, #0xa0]
  9a6e60: b9000001     	str	w1, [x0]
  9a6e64: 9100a3e0     	add	x0, sp, #0x28
  9a6e68: 11001000     	add	w0, w0, #0x4
  9a6e6c: 2a0003e0     	mov	w0, w0
  9a6e70: b940b7e1     	ldr	w1, [sp, #0xb4]
  9a6e74: b9000001     	str	w1, [x0]
  9a6e78: 9100a3e0     	add	x0, sp, #0x28
  9a6e7c: 2a0003f3     	mov	w19, w0
  9a6e80: b0007ae0     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  9a6e84: b9422c00     	ldr	w0, [x0, #0x22c]
  9a6e88: 97e07f6d     	bl	0x1c6c3c <unsigned int ghidra_bitcast<unsigned int, float>(float const&)>
  9a6e8c: b9000260     	str	w0, [x19]
  9a6e90: 9100a3e0     	add	x0, sp, #0x28
  9a6e94: 11002000     	add	w0, w0, #0x8
  9a6e98: 2a0003e0     	mov	w0, w0
  9a6e9c: b940b3e1     	ldr	w1, [sp, #0xb0]
  9a6ea0: b9000001     	str	w1, [x0]
  9a6ea4: 9100a3e0     	add	x0, sp, #0x28
  9a6ea8: 11003000     	add	w0, w0, #0xc
  9a6eac: 2a0003e0     	mov	w0, w0
  9a6eb0: b900001f     	str	wzr, [x0]
  9a6eb4: 9100a3e0     	add	x0, sp, #0x28
  9a6eb8: 52800401     	mov	w1, #0x20               // =32
  9a6ebc: 97e101e0     	bl	0x1e763c <ghidra_bytes<16>::operator<<(int) const>
  9a6ec0: a90887e0     	stp	x0, x1, [sp, #0x88]
  9a6ec4: 910223e0     	add	x0, sp, #0x88
  9a6ec8: 97e1022b     	bl	0x1e7774 <ghidra_bytes<16>::operator DvarLimits<DvarLimits, void>() const>
  9a6ecc: aa0003e2     	mov	x2, x0
  9a6ed0: aa0103e3     	mov	x3, x1
  9a6ed4: b00041c0     	adrp	x0, 0x11df000 <NAN+0x490>
  9a6ed8: 11360007     	add	w7, w0, #0xd80
  9a6edc: aa0203e5     	mov	x5, x2
  9a6ee0: aa0303e6     	mov	x6, x3
  9a6ee4: a94593e3     	ldp	x3, x4, [sp, #0x58]
  9a6ee8: 52880002     	mov	w2, #0x4000             // =16384
  9a6eec: 72a00102     	movk	w2, #0x8, lsl #16
  9a6ef0: 52800041     	mov	w1, #0x2                // =2
  9a6ef4: b00041c0     	adrp	x0, 0x11df000 <NAN+0x490>
  9a6ef8: 11366000     	add	w0, w0, #0xd98
  9a6efc: 97dfcd3f     	bl	0x19a3f8 <dvar_t* Dvar_RegisterVariant<char const*, dvarType_t__enumerators, int, DvarValue, DvarLimits, char const*>(char const*, dvarType_t__enumerators, int, DvarValue, DvarLimits, char const*)>
  9a6f00: 2a0003e1     	mov	w1, w0
  9a6f04: 90007b00     	adrp	x0, 0x1906000 <_GLOBAL_OFFSET_TABLE_+0x9a98>
  9a6f08: b9438800     	ldr	w0, [x0, #0x388]
  9a6f0c: b9000001     	str	w1, [x0]
  9a6f10: b00041c0     	adrp	x0, 0x11df000 <NAN+0x490>
  9a6f14: 1136c005     	add	w5, w0, #0xdb0
  9a6f18: 52880004     	mov	w4, #0x4000             // =16384
  9a6f1c: 72a00104     	movk	w4, #0x8, lsl #16
  9a6f20: 52803e83     	mov	w3, #0x1f4              // =500
  9a6f24: 52800022     	mov	w2, #0x1                // =1
  9a6f28: 52800c81     	mov	w1, #0x64               // =100
  9a6f2c: b00041c0     	adrp	x0, 0x11df000 <NAN+0x490>
  9a6f30: 11378000     	add	w0, w0, #0xde0
  9a6f34: 97fff830     	bl	0x9a4ff4 <_Dvar_RegisterInt(char*, int, int, int, unsigned int, char*)>
  9a6f38: 2a0003e1     	mov	w1, w0
  9a6f3c: b0007b00     	adrp	x0, 0x1907000 <_GLOBAL_OFFSET_TABLE_+0xaa98>
  9a6f40: b940a400     	ldr	w0, [x0, #0xa4]
  9a6f44: b9000001     	str	w1, [x0]
  9a6f48: b00041c0     	adrp	x0, 0x11df000 <NAN+0x490>
  9a6f4c: 1137e005     	add	w5, w0, #0xdf8
  9a6f50: 52880004     	mov	w4, #0x4000             // =16384
  9a6f54: 72a00104     	movk	w4, #0x8, lsl #16
  9a6f58: 52800103     	mov	w3, #0x8                // =8
  9a6f5c: 52800002     	mov	w2, #0x0                // =0
  9a6f60: 52800101     	mov	w1, #0x8                // =8
  9a6f64: b00041c0     	adrp	x0, 0x11df000 <NAN+0x490>
  9a6f68: 11388000     	add	w0, w0, #0xe20
  9a6f6c: 97fff822     	bl	0x9a4ff4 <_Dvar_RegisterInt(char*, int, int, int, unsigned int, char*)>
  9a6f70: 2a0003e1     	mov	w1, w0
  9a6f74: b0007ae0     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  9a6f78: b9488400     	ldr	w0, [x0, #0x884]
  9a6f7c: b9000001     	str	w1, [x0]
  9a6f80: b00041c0     	adrp	x0, 0x11df000 <NAN+0x490>
  9a6f84: 1138c005     	add	w5, w0, #0xe30
  9a6f88: 52880004     	mov	w4, #0x4000             // =16384
  9a6f8c: 72a00104     	movk	w4, #0x8, lsl #16
  9a6f90: 12b00003     	mov	w3, #0x7fffffff         // =2147483647
  9a6f94: 52800002     	mov	w2, #0x0                // =0
  9a6f98: 52800001     	mov	w1, #0x0                // =0
  9a6f9c: b00041c0     	adrp	x0, 0x11df000 <NAN+0x490>
  9a6fa0: 1139a000     	add	w0, w0, #0xe68
  9a6fa4: 97fff814     	bl	0x9a4ff4 <_Dvar_RegisterInt(char*, int, int, int, unsigned int, char*)>
  9a6fa8: 2a0003e1     	mov	w1, w0
  9a6fac: d0007ae0     	adrp	x0, 0x1904000 <_GLOBAL_OFFSET_TABLE_+0x7a98>
  9a6fb0: b94d2c00     	ldr	w0, [x0, #0xd2c]
  9a6fb4: b9000001     	str	w1, [x0]
  9a6fb8: b00041c0     	adrp	x0, 0x11df000 <NAN+0x490>
  9a6fbc: 1139e003     	add	w3, w0, #0xe78
  9a6fc0: 52800302     	mov	w2, #0x18               // =24
  9a6fc4: 52800001     	mov	w1, #0x0                // =0
  9a6fc8: b00041c0     	adrp	x0, 0x11df000 <NAN+0x490>
  9a6fcc: 113a2000     	add	w0, w0, #0xe88
  9a6fd0: 97fff664     	bl	0x9a4960 <_Dvar_RegisterBool(char*, bool, unsigned int, char*)>
  9a6fd4: 2a0003e1     	mov	w1, w0
  9a6fd8: 90007ae0     	adrp	x0, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  9a6fdc: b944a400     	ldr	w0, [x0, #0x4a4]
  9a6fe0: b9000001     	str	w1, [x0]
  9a6fe4: b00041c0     	adrp	x0, 0x11df000 <NAN+0x490>
  9a6fe8: 113a6003     	add	w3, w0, #0xe98
  9a6fec: 52a00042     	mov	w2, #0x20000            // =131072
  9a6ff0: 52800001     	mov	w1, #0x0                // =0
  9a6ff4: b00041c0     	adrp	x0, 0x11df000 <NAN+0x490>
  9a6ff8: 113b0000     	add	w0, w0, #0xec0
  9a6ffc: 97fff659     	bl	0x9a4960 <_Dvar_RegisterBool(char*, bool, unsigned int, char*)>
  9a7000: 2a0003e1     	mov	w1, w0
  9a7004: d0007ac0     	adrp	x0, 0x1901000 <_GLOBAL_OFFSET_TABLE_+0x4a98>
  9a7008: b9429800     	ldr	w0, [x0, #0x298]
  9a700c: b9000001     	str	w1, [x0]
  9a7010: 94000975     	bl	0x9a95e4 <Dvar_AddCommands()>
  9a7014: d503201f     	nop
  9a7018: f9400bf3     	ldr	x19, [sp, #0x10]
  9a701c: a8cc7bfd     	ldp	x29, x30, [sp], #0xc0
  9a7020: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

0090b82c <scrpluto_cmdExec(int)>:
  90b82c: d11083ff     	sub	sp, sp, #0x420
  90b830: a9007bfd     	stp	x29, x30, [sp]
  90b834: 910003fd     	mov	x29, sp
  90b838: b9001fe0     	str	w0, [sp, #0x1c]
  90b83c: 52800001     	mov	w1, #0x0                // =0
  90b840: b9401fe0     	ldr	w0, [sp, #0x1c]
  90b844: 94005c5f     	bl	0x9229c0 <Scr_GetString(int, unsigned int)>
  90b848: 2a0003e0     	mov	w0, w0
  90b84c: 910083e4     	add	x4, sp, #0x20
  90b850: 2a0003e3     	mov	w3, w0
  90b854: f0004660     	adrp	x0, 0x11da000 <NAN+0x258>
  90b858: 11194002     	add	w2, w0, #0x650
  90b85c: 52807fc1     	mov	w1, #0x3fe              // =1022
  90b860: 2a0403e0     	mov	w0, w4
  90b864: 940bff1b     	bl	0xc0b4d0 <_snprintf(char*, unsigned int, char*, ...)>
  90b868: 39107bff     	strb	wzr, [sp, #0x41e]
  90b86c: 910083e3     	add	x3, sp, #0x20
  90b870: f0004660     	adrp	x0, 0x11da000 <NAN+0x258>
  90b874: 1130e002     	add	w2, w0, #0xc38
  90b878: 52808001     	mov	w1, #0x400              // =1024
  90b87c: 2a0303e0     	mov	w0, w3
  90b880: 97fff387     	bl	0x90869c <scrcustom_cat(char*, int, char const*)>
  90b884: 910083e0     	add	x0, sp, #0x20
  90b888: 2a0003e1     	mov	w1, w0
  90b88c: 52800000     	mov	w0, #0x0                // =0
  90b890: 97ff2a01     	bl	0x8d6094 <Cbuf_AddText(unsigned int, char*)>
  90b894: d503201f     	nop
  90b898: a9407bfd     	ldp	x29, x30, [sp]
  90b89c: 911083ff     	add	sp, sp, #0x420
  90b8a0: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

0090b9bc <scrpluto_cmdExec_sv()>:
  90b9bc: a9bf7bfd     	stp	x29, x30, [sp, #-0x10]!
  90b9c0: 910003fd     	mov	x29, sp
  90b9c4: 52800000     	mov	w0, #0x0                // =0
  90b9c8: 97ffff99     	bl	0x90b82c <scrpluto_cmdExec(int)>
  90b9cc: d503201f     	nop
  90b9d0: a8c17bfd     	ldp	x29, x30, [sp], #0x10
  90b9d4: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

01000280 <ghidra_copy_image_data>:
 1000280: a9bd7bfd     	stp	x29, x30, [sp, #-0x30]!
 1000284: 910003fd     	mov	x29, sp
 1000288: b00187e0     	adrp	x0, 0x40fd000 <zero_gravity_names+0x30>
 100028c: 9138e000     	add	x0, x0, #0xe38
 1000290: 39400000     	ldrb	w0, [x0]
 1000294: 12000000     	and	w0, w0, #0x1
 1000298: 7100001f     	cmp	w0, #0x0
 100029c: 540014a1     	b.ne	0x1000530 <ghidra_copy_image_data+0x2b0>
 10002a0: b00187e0     	adrp	x0, 0x40fd000 <zero_gravity_names+0x30>
 10002a4: 9138e000     	add	x0, x0, #0xe38
 10002a8: 52800021     	mov	w1, #0x1                // =1
 10002ac: 39000001     	strb	w1, [x0]
 10002b0: b9002fff     	str	wzr, [sp, #0x2c]
 10002b4: 14000067     	b	0x1000450 <ghidra_copy_image_data+0x1d0>
 10002b8: d0003f00     	adrp	x0, 0x17e2000 <___real_442f0000>
 10002bc: 91166002     	add	x2, x0, #0x598
 10002c0: b9402fe1     	ldr	w1, [sp, #0x2c]
 10002c4: 2a0103e0     	mov	w0, w1
 10002c8: 531f7800     	lsl	w0, w0, #1
 10002cc: 0b010000     	add	w0, w0, w1
 10002d0: 531e7400     	lsl	w0, w0, #2
 10002d4: 93407c00     	sxtw	x0, w0
 10002d8: 8b000040     	add	x0, x2, x0
 10002dc: b9400800     	ldr	w0, [x0, #0x8]
 10002e0: 7100281f     	cmp	w0, #0xa
 10002e4: 54000221     	b.ne	0x1000328 <ghidra_copy_image_data+0xa8>
 10002e8: d0003f00     	adrp	x0, 0x17e2000 <___real_442f0000>
 10002ec: 91166002     	add	x2, x0, #0x598
 10002f0: b9402fe1     	ldr	w1, [sp, #0x2c]
 10002f4: 2a0103e0     	mov	w0, w1
 10002f8: 531f7800     	lsl	w0, w0, #1
 10002fc: 0b010000     	add	w0, w0, w1
 1000300: 531e7400     	lsl	w0, w0, #2
 1000304: 93407c00     	sxtw	x0, w0
 1000308: b8606840     	ldr	w0, [x2, x0]
 100030c: 97ffff57     	bl	0x1000068 <ghidra_is_x87_value(void const*)>
 1000310: 12001c00     	and	w0, w0, #0xff
 1000314: 12000000     	and	w0, w0, #0x1
 1000318: 7100001f     	cmp	w0, #0x0
 100031c: 54000060     	b.eq	0x1000328 <ghidra_copy_image_data+0xa8>
 1000320: 52800020     	mov	w0, #0x1                // =1
 1000324: 14000002     	b	0x100032c <ghidra_copy_image_data+0xac>
 1000328: 52800000     	mov	w0, #0x0                // =0
 100032c: 12000000     	and	w0, w0, #0x1
 1000330: 7100001f     	cmp	w0, #0x0
 1000334: 540003e0     	b.eq	0x10003b0 <ghidra_copy_image_data+0x130>
 1000338: d0003f00     	adrp	x0, 0x17e2000 <___real_442f0000>
 100033c: 91166002     	add	x2, x0, #0x598
 1000340: b9402fe1     	ldr	w1, [sp, #0x2c]
 1000344: 2a0103e0     	mov	w0, w1
 1000348: 531f7800     	lsl	w0, w0, #1
 100034c: 0b010000     	add	w0, w0, w1
 1000350: 531e7400     	lsl	w0, w0, #2
 1000354: 93407c00     	sxtw	x0, w0
 1000358: 8b000040     	add	x0, x2, x0
 100035c: b9400401     	ldr	w1, [x0, #0x4]
 1000360: 900047e0     	adrp	x0, 0x18fc000 <LUI_UIElementMethods_S7INIT_fallback+0x3e8>
 1000364: b947c000     	ldr	w0, [x0, #0x7c0]
 1000368: 0b000020     	add	w0, w1, w0
 100036c: 2a0003e0     	mov	w0, w0
 1000370: 97ffff72     	bl	0x1000138 <ghidra_x87_to_double(unsigned char const*)>
 1000374: 1e60401f     	fmov	d31, d0
 1000378: fd0013ff     	str	d31, [sp, #0x20]
 100037c: d0003f00     	adrp	x0, 0x17e2000 <___real_442f0000>
 1000380: 91166002     	add	x2, x0, #0x598
 1000384: b9402fe1     	ldr	w1, [sp, #0x2c]
 1000388: 2a0103e0     	mov	w0, w1
 100038c: 531f7800     	lsl	w0, w0, #1
 1000390: 0b010000     	add	w0, w0, w1
 1000394: 531e7400     	lsl	w0, w0, #2
 1000398: 93407c00     	sxtw	x0, w0
 100039c: b8606840     	ldr	w0, [x2, x0]
 10003a0: 910083e1     	add	x1, sp, #0x20
 10003a4: 52800102     	mov	w2, #0x8                // =8
 10003a8: 97c6374c     	bl	0x18e0d8 <ghidra_detail::copy_bytes(void*, void const*, unsigned int)>
 10003ac: 14000026     	b	0x1000444 <ghidra_copy_image_data+0x1c4>
 10003b0: d0003f00     	adrp	x0, 0x17e2000 <___real_442f0000>
 10003b4: 91166002     	add	x2, x0, #0x598
 10003b8: b9402fe1     	ldr	w1, [sp, #0x2c]
 10003bc: 2a0103e0     	mov	w0, w1
 10003c0: 531f7800     	lsl	w0, w0, #1
 10003c4: 0b010000     	add	w0, w0, w1
 10003c8: 531e7400     	lsl	w0, w0, #2
 10003cc: 93407c00     	sxtw	x0, w0
 10003d0: b8606843     	ldr	w3, [x2, x0]
 10003d4: d0003f00     	adrp	x0, 0x17e2000 <___real_442f0000>
 10003d8: 91166002     	add	x2, x0, #0x598
 10003dc: b9402fe1     	ldr	w1, [sp, #0x2c]
 10003e0: 2a0103e0     	mov	w0, w1
 10003e4: 531f7800     	lsl	w0, w0, #1
 10003e8: 0b010000     	add	w0, w0, w1
 10003ec: 531e7400     	lsl	w0, w0, #2
 10003f0: 93407c00     	sxtw	x0, w0
 10003f4: 8b000040     	add	x0, x2, x0
 10003f8: b9400401     	ldr	w1, [x0, #0x4]
 10003fc: 900047e0     	adrp	x0, 0x18fc000 <LUI_UIElementMethods_S7INIT_fallback+0x3e8>
 1000400: b947c000     	ldr	w0, [x0, #0x7c0]
 1000404: 0b000020     	add	w0, w1, w0
 1000408: 2a0003e4     	mov	w4, w0
 100040c: d0003f00     	adrp	x0, 0x17e2000 <___real_442f0000>
 1000410: 91166002     	add	x2, x0, #0x598
 1000414: b9402fe1     	ldr	w1, [sp, #0x2c]
 1000418: 2a0103e0     	mov	w0, w1
 100041c: 531f7800     	lsl	w0, w0, #1
 1000420: 0b010000     	add	w0, w0, w1
 1000424: 531e7400     	lsl	w0, w0, #2
 1000428: 93407c00     	sxtw	x0, w0
 100042c: 8b000040     	add	x0, x2, x0
 1000430: b9400800     	ldr	w0, [x0, #0x8]
 1000434: 2a0003e2     	mov	w2, w0
 1000438: 2a0403e1     	mov	w1, w4
 100043c: 2a0303e0     	mov	w0, w3
 1000440: 97c63726     	bl	0x18e0d8 <ghidra_detail::copy_bytes(void*, void const*, unsigned int)>
 1000444: b9402fe0     	ldr	w0, [sp, #0x2c]
 1000448: 11000400     	add	w0, w0, #0x1
 100044c: b9002fe0     	str	w0, [sp, #0x2c]
 1000450: b9402fe1     	ldr	w1, [sp, #0x2c]
 1000454: 5296a280     	mov	w0, #0xb514             // =46356
 1000458: 6b00003f     	cmp	w1, w0
 100045c: 54fff2e9     	b.ls	0x10002b8 <ghidra_copy_image_data+0x38>
 1000460: b9002bff     	str	wzr, [sp, #0x28]
 1000464: 1400002a     	b	0x100050c <ghidra_copy_image_data+0x28c>
 1000468: f0004340     	adrp	x0, 0x186b000 <vp8_extra_bits+0x38>
 100046c: 913f4001     	add	x1, x0, #0xfd0
 1000470: b9402be0     	ldr	w0, [sp, #0x28]
 1000474: 531c6c00     	lsl	w0, w0, #4
 1000478: 93407c00     	sxtw	x0, w0
 100047c: 8b000020     	add	x0, x1, x0
 1000480: b9400802     	ldr	w2, [x0, #0x8]
 1000484: f0004340     	adrp	x0, 0x186b000 <vp8_extra_bits+0x38>
 1000488: 913f4001     	add	x1, x0, #0xfd0
 100048c: b9402be0     	ldr	w0, [sp, #0x28]
 1000490: 531c6c00     	lsl	w0, w0, #4
 1000494: 93407c00     	sxtw	x0, w0
 1000498: 8b000020     	add	x0, x1, x0
 100049c: b9400c00     	ldr	w0, [x0, #0xc]
 10004a0: 2a0003e1     	mov	w1, w0
 10004a4: 2a0203e0     	mov	w0, w2
 10004a8: 0b000020     	add	w0, w1, w0
 10004ac: 2a0003e0     	mov	w0, w0
 10004b0: b9001fe0     	str	w0, [sp, #0x1c]
 10004b4: f0004340     	adrp	x0, 0x186b000 <vp8_extra_bits+0x38>
 10004b8: 913f4001     	add	x1, x0, #0xfd0
 10004bc: b9402be0     	ldr	w0, [sp, #0x28]
 10004c0: 531c6c00     	lsl	w0, w0, #4
 10004c4: 93407c00     	sxtw	x0, w0
 10004c8: b8606822     	ldr	w2, [x1, x0]
 10004cc: f0004340     	adrp	x0, 0x186b000 <vp8_extra_bits+0x38>
 10004d0: 913f4001     	add	x1, x0, #0xfd0
 10004d4: b9402be0     	ldr	w0, [sp, #0x28]
 10004d8: 531c6c00     	lsl	w0, w0, #4
 10004dc: 93407c00     	sxtw	x0, w0
 10004e0: 8b000020     	add	x0, x1, x0
 10004e4: b9400400     	ldr	w0, [x0, #0x4]
 10004e8: 2a0203e1     	mov	w1, w2
 10004ec: 0b010000     	add	w0, w0, w1
 10004f0: 2a0003e0     	mov	w0, w0
 10004f4: 910073e1     	add	x1, sp, #0x1c
 10004f8: 52800082     	mov	w2, #0x4                // =4
 10004fc: 97c636f7     	bl	0x18e0d8 <ghidra_detail::copy_bytes(void*, void const*, unsigned int)>
 1000500: b9402be0     	ldr	w0, [sp, #0x28]
 1000504: 11000400     	add	w0, w0, #0x1
 1000508: b9002be0     	str	w0, [sp, #0x28]
 100050c: f0004340     	adrp	x0, 0x186b000 <vp8_extra_bits+0x38>
 1000510: 913f4001     	add	x1, x0, #0xfd0
 1000514: b9402be0     	ldr	w0, [sp, #0x28]
 1000518: 531c6c00     	lsl	w0, w0, #4
 100051c: 93407c00     	sxtw	x0, w0
 1000520: b8606820     	ldr	w0, [x1, x0]
 1000524: f100001f     	cmp	x0, #0x0
 1000528: 54fffa01     	b.ne	0x1000468 <ghidra_copy_image_data+0x1e8>
 100052c: 14000002     	b	0x1000534 <ghidra_copy_image_data+0x2b4>
 1000530: d503201f     	nop
 1000534: a8c37bfd     	ldp	x29, x30, [sp], #0x30
 1000538: d65f03c0     	ret
