
/home/elo/.hermes/evidence/t6requiem-2.3-apk/extracted/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

0087d4f0 <PlayerCmd_setOrigin(scr_entref_t)>:
  87d4f0: a9bb7bfd     	stp	x29, x30, [sp, #-0x50]!
  87d4f4: 910003fd     	mov	x29, sp
  87d4f8: f9000fe0     	str	x0, [sp, #0x18]
  87d4fc: 910063e0     	add	x0, sp, #0x18
  87d500: 2a0003e0     	mov	w0, w0
  87d504: b9400000     	ldr	w0, [x0]
  87d508: 53107c00     	lsr	w0, w0, #16
  87d50c: 7100001f     	cmp	w0, #0x0
  87d510: 54000541     	b.ne	0x87d5b8 <PlayerCmd_setOrigin(scr_entref_t)+0xc8>
  87d514: 910063e0     	add	x0, sp, #0x18
  87d518: 2a0003e0     	mov	w0, w0
  87d51c: b9400000     	ldr	w0, [x0]
  87d520: 12003c00     	and	w0, w0, #0xffff
  87d524: b90047e0     	str	w0, [sp, #0x44]
  87d528: b94047e1     	ldr	w1, [sp, #0x44]
  87d52c: 52806380     	mov	w0, #0x31c              // =796
  87d530: 1b007c21     	mul	w1, w1, w0
  87d534: 90008700     	adrp	x0, 0x195d000 <_GLOBAL_OFFSET_TABLE_+0x6670>
  87d538: b94c1c00     	ldr	w0, [x0, #0xc1c]
  87d53c: 0b000020     	add	w0, w1, w0
  87d540: b9004be0     	str	w0, [sp, #0x48]
  87d544: 90008701     	adrp	x1, 0x195d000 <_GLOBAL_OFFSET_TABLE_+0x6670>
  87d548: b94c1c21     	ldr	w1, [x1, #0xc1c]
  87d54c: b94047e2     	ldr	w2, [sp, #0x44]
  87d550: 52806380     	mov	w0, #0x31c              // =796
  87d554: 1b007c40     	mul	w0, w2, w0
  87d558: 11054000     	add	w0, w0, #0x150
  87d55c: 93407c00     	sxtw	x0, w0
  87d560: 8b000020     	add	x0, x1, x0
  87d564: b9400400     	ldr	w0, [x0, #0x4]
  87d568: f100001f     	cmp	x0, #0x0
  87d56c: 54000421     	b.ne	0x87d5f0 <PlayerCmd_setOrigin(scr_entref_t)+0x100>
  87d570: b94047e1     	ldr	w1, [sp, #0x44]
  87d574: b0004c80     	adrp	x0, 0x120e000 <NAN+0x9e8>
  87d578: 110a8000     	add	w0, w0, #0x2a0
  87d57c: 9419bec5     	bl	0xeed090 <va(char*, ...)>
  87d580: b90043e0     	str	w0, [sp, #0x40]
  87d584: f00086c0     	adrp	x0, 0x1958000 <_GLOBAL_OFFSET_TABLE_+0x1670>
  87d588: b94bc800     	ldr	w0, [x0, #0xbc8]
  87d58c: 12800001     	mov	w1, #-0x1               // =-1
  87d590: b9000c01     	str	w1, [x0, #0xc]
  87d594: b94043e1     	ldr	w1, [sp, #0x40]
  87d598: 52800000     	mov	w0, #0x0                // =0
  87d59c: 97f17b61     	bl	0x4dc320 <Scr_SetErrorMessage(int, char*)>
  87d5a0: f0008700     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  87d5a4: b9406400     	ldr	w0, [x0, #0x64]
  87d5a8: 3900581f     	strb	wzr, [x0, #0x16]
  87d5ac: 52800000     	mov	w0, #0x0                // =0
  87d5b0: 97f146e8     	bl	0x4cf150 <Scr_ErrorInternal(int)>
  87d5b4: 1400000f     	b	0x87d5f0 <PlayerCmd_setOrigin(scr_entref_t)+0x100>
  87d5b8: f00086c0     	adrp	x0, 0x1958000 <_GLOBAL_OFFSET_TABLE_+0x1670>
  87d5bc: b94bc800     	ldr	w0, [x0, #0xbc8]
  87d5c0: 12800001     	mov	w1, #-0x1               // =-1
  87d5c4: b9000c01     	str	w1, [x0, #0xc]
  87d5c8: b0004c80     	adrp	x0, 0x120e000 <NAN+0x9e8>
  87d5cc: 110b0001     	add	w1, w0, #0x2c0
  87d5d0: 52800000     	mov	w0, #0x0                // =0
  87d5d4: 97f17b53     	bl	0x4dc320 <Scr_SetErrorMessage(int, char*)>
  87d5d8: f0008700     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  87d5dc: b9406400     	ldr	w0, [x0, #0x64]
  87d5e0: 3900581f     	strb	wzr, [x0, #0x16]
  87d5e4: 52800000     	mov	w0, #0x0                // =0
  87d5e8: 97f146da     	bl	0x4cf150 <Scr_ErrorInternal(int)>
  87d5ec: b9004bff     	str	wzr, [sp, #0x48]
  87d5f0: 9100a3e0     	add	x0, sp, #0x28
  87d5f4: 2a0003e2     	mov	w2, w0
  87d5f8: 52800001     	mov	w1, #0x0                // =0
  87d5fc: 52800000     	mov	w0, #0x0                // =0
  87d600: 9402aebd     	bl	0x9290f4 <Scr_GetVector(int, unsigned int, vec3_t*)>
  87d604: b9404be0     	ldr	w0, [sp, #0x48]
  87d608: 7100001f     	cmp	w0, #0x0
  87d60c: 54000061     	b.ne	0x87d618 <PlayerCmd_setOrigin(scr_entref_t)+0x128>
  87d610: b9004fff     	str	wzr, [sp, #0x4c]
  87d614: 14000007     	b	0x87d630 <PlayerCmd_setOrigin(scr_entref_t)+0x140>
  87d618: b9404be0     	ldr	w0, [sp, #0x48]
  87d61c: b9400000     	ldr	w0, [x0]
  87d620: b9004fe0     	str	w0, [sp, #0x4c]
  87d624: b9404fe0     	ldr	w0, [sp, #0x4c]
  87d628: 710ffc1f     	cmp	w0, #0x3ff
  87d62c: 540000ed     	b.le	0x87d648 <PlayerCmd_setOrigin(scr_entref_t)+0x158>
  87d630: b9404fe2     	ldr	w2, [sp, #0x4c]
  87d634: b0004c80     	adrp	x0, 0x120e000 <NAN+0x9e8>
  87d638: 111aa001     	add	w1, w0, #0x6a8
  87d63c: 52800020     	mov	w0, #0x1                // =1
  87d640: 9401f372     	bl	0x8fa408 <Com_Error(int, char*, ...)>
  87d644: 14000002     	b	0x87d64c <PlayerCmd_setOrigin(scr_entref_t)+0x15c>
  87d648: d503201f     	nop
  87d64c: b9404be0     	ldr	w0, [sp, #0x48]
  87d650: 3903e01f     	strb	wzr, [x0, #0xf8]
  87d654: b9404be0     	ldr	w0, [sp, #0x48]
  87d658: b9400000     	ldr	w0, [x0]
  87d65c: 531b6801     	lsl	w1, w0, #5
  87d660: d00086c2     	adrp	x2, 0x1957000 <_GLOBAL_OFFSET_TABLE_+0x670>
  87d664: b94f7442     	ldr	w2, [x2, #0xf74]
  87d668: 5283c200     	mov	w0, #0x1e10             // =7696
  87d66c: 0b000040     	add	w0, w2, w0
  87d670: 0b000020     	add	w0, w1, w0
  87d674: 2a0003e0     	mov	w0, w0
  87d678: 940170b5     	bl	0x8d994c <CM_UnlinkEntity(svEntity_s*)>
  87d67c: b9404be0     	ldr	w0, [sp, #0x48]
  87d680: b9415400     	ldr	w0, [x0, #0x154]
  87d684: b9003fe0     	str	w0, [sp, #0x3c]
  87d688: bd402bff     	ldr	s31, [sp, #0x28]
  87d68c: b9403fe0     	ldr	w0, [sp, #0x3c]
  87d690: bd00281f     	str	s31, [x0, #0x28]
  87d694: bd402fff     	ldr	s31, [sp, #0x2c]
  87d698: b9403fe0     	ldr	w0, [sp, #0x3c]
  87d69c: bd002c1f     	str	s31, [x0, #0x2c]
  87d6a0: bd4033ff     	ldr	s31, [sp, #0x30]
  87d6a4: b9403fe0     	ldr	w0, [sp, #0x3c]
  87d6a8: bd00301f     	str	s31, [x0, #0x30]
  87d6ac: b9404be0     	ldr	w0, [sp, #0x48]
  87d6b0: b9415400     	ldr	w0, [x0, #0x154]
  87d6b4: bd40301e     	ldr	s30, [x0, #0x30]
  87d6b8: b0008700     	adrp	x0, 0x195e000 <_GLOBAL_OFFSET_TABLE_+0x7670>
  87d6bc: b94c8c00     	ldr	w0, [x0, #0xc8c]
  87d6c0: bd40001f     	ldr	s31, [x0]
  87d6c4: b9404be0     	ldr	w0, [sp, #0x48]
  87d6c8: b9415400     	ldr	w0, [x0, #0x154]
  87d6cc: 1e3f2bdf     	fadd	s31, s30, s31
  87d6d0: bd00301f     	str	s31, [x0, #0x30]
  87d6d4: b9404be0     	ldr	w0, [sp, #0x48]
  87d6d8: b9415400     	ldr	w0, [x0, #0x154]
  87d6dc: 1103f000     	add	w0, w0, #0xfc
  87d6e0: b9003be0     	str	w0, [sp, #0x38]
  87d6e4: b9403be0     	ldr	w0, [sp, #0x38]
  87d6e8: b9400000     	ldr	w0, [x0]
  87d6ec: 521f0001     	eor	w1, w0, #0x2
  87d6f0: b9403be0     	ldr	w0, [sp, #0x38]
  87d6f4: b9000001     	str	w1, [x0]
  87d6f8: b9404be0     	ldr	w0, [sp, #0x48]
  87d6fc: b9415400     	ldr	w0, [x0, #0x154]
  87d700: aa0003e4     	mov	x4, x0
  87d704: b9404be0     	ldr	w0, [sp, #0x48]
  87d708: 52800023     	mov	w3, #0x1                // =1
  87d70c: 52800022     	mov	w2, #0x1                // =1
  87d710: 2a0003e1     	mov	w1, w0
  87d714: 2a0403e0     	mov	w0, w4
  87d718: 97e8aafc     	bl	0x2a8308 <BG_PlayerStateToEntityState(playerState_s*, entityState_s*, int, unsigned char)>
  87d71c: b9404be0     	ldr	w0, [sp, #0x48]
  87d720: b9415400     	ldr	w0, [x0, #0x154]
  87d724: b9003fe0     	str	w0, [sp, #0x3c]
  87d728: b9403fe0     	ldr	w0, [sp, #0x3c]
  87d72c: bd40281f     	ldr	s31, [x0, #0x28]
  87d730: b9404be0     	ldr	w0, [sp, #0x48]
  87d734: bd01341f     	str	s31, [x0, #0x134]
  87d738: b9403fe0     	ldr	w0, [sp, #0x3c]
  87d73c: bd402c1f     	ldr	s31, [x0, #0x2c]
  87d740: b9404be0     	ldr	w0, [sp, #0x48]
  87d744: bd01381f     	str	s31, [x0, #0x138]
  87d748: b9403fe0     	ldr	w0, [sp, #0x3c]
  87d74c: bd40301f     	ldr	s31, [x0, #0x30]
  87d750: b9404be0     	ldr	w0, [sp, #0x48]
  87d754: bd013c1f     	str	s31, [x0, #0x13c]
  87d758: b9404be0     	ldr	w0, [sp, #0x48]
  87d75c: 941c88b2     	bl	0xf9fa24 <SV_LinkEntity(gentity_t*)>
  87d760: d503201f     	nop
  87d764: a8c57bfd     	ldp	x29, x30, [sp], #0x50
  87d768: d65f03c0     	ret
