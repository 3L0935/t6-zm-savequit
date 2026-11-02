
/tmp/owl-getfunction-guest.elf:	file format elf32-unknown

Disassembly of section .text:

009229c0 <Scr_GetString(int, unsigned int)>:
  9229c0: a9bd7bfd     	stp	x29, x30, [sp, #-0x30]!
  9229c4: 910003fd     	mov	x29, sp
  9229c8: b9001fe0     	str	w0, [sp, #0x1c]
  9229cc: b9001be1     	str	w1, [sp, #0x18]
  9229d0: b9401be1     	ldr	w1, [sp, #0x18]
  9229d4: b9401fe0     	ldr	w0, [sp, #0x1c]
  9229d8: 97fffc38     	bl	0x921ab8 <Scr_GetConstString(int, unsigned int)>
  9229dc: b9002fe0     	str	w0, [sp, #0x2c]
  9229e0: b9402fe0     	ldr	w0, [sp, #0x2c]
  9229e4: 7100001f     	cmp	w0, #0x0
  9229e8: 540001c0     	b.eq	0x922a20 <Scr_GetString(int, unsigned int)+0x60>
  9229ec: b0007f00     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  9229f0: b945d800     	ldr	w0, [x0, #0x5d8]
  9229f4: b9400002     	ldr	w2, [x0]
  9229f8: b9402fe1     	ldr	w1, [sp, #0x2c]
  9229fc: 2a0103e0     	mov	w0, w1
  922a00: 531f7800     	lsl	w0, w0, #1
  922a04: 0b010000     	add	w0, w0, w1
  922a08: 531d7000     	lsl	w0, w0, #3
  922a0c: 11001000     	add	w0, w0, #0x4
  922a10: 2a0203e1     	mov	w1, w2
  922a14: 0b010000     	add	w0, w0, w1
  922a18: 2a0003e0     	mov	w0, w0
  922a1c: 14000002     	b	0x922a24 <Scr_GetString(int, unsigned int)+0x64>
  922a20: d2800000     	mov	x0, #0x0                // =0
  922a24: a8c37bfd     	ldp	x29, x30, [sp], #0x30
  922a28: d65f03c0     	ret


/tmp/owl-getfunction-guest.elf:	file format elf32-unknown

Disassembly of section .text:

0091fd4c <Scr_AddUndefined(int)>:
  91fd4c: a9bd7bfd     	stp	x29, x30, [sp, #-0x30]!
  91fd50: 910003fd     	mov	x29, sp
  91fd54: b9001fe0     	str	w0, [sp, #0x1c]
  91fd58: d0007f21     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  91fd5c: b94c0c21     	ldr	w1, [x1, #0xc0c]
  91fd60: b9401fe2     	ldr	w2, [sp, #0x1c]
  91fd64: 52885500     	mov	w0, #0x42a8             // =17064
  91fd68: 1b007c40     	mul	w0, w2, w0
  91fd6c: 11004000     	add	w0, w0, #0x10
  91fd70: 93407c00     	sxtw	x0, w0
  91fd74: 8b000020     	add	x0, x1, x0
  91fd78: b9400c00     	ldr	w0, [x0, #0xc]
  91fd7c: 7100001f     	cmp	w0, #0x0
  91fd80: 54000060     	b.eq	0x91fd8c <Scr_AddUndefined(int)+0x40>
  91fd84: b9401fe0     	ldr	w0, [sp, #0x1c]
  91fd88: 94000312     	bl	0x9209d0 <Scr_ClearOutParams(int)>
  91fd8c: d0007f21     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  91fd90: b94c0c21     	ldr	w1, [x1, #0xc0c]
  91fd94: b9401fe2     	ldr	w2, [sp, #0x1c]
  91fd98: 52885500     	mov	w0, #0x42a8             // =17064
  91fd9c: 1b007c40     	mul	w0, w2, w0
  91fda0: 11004000     	add	w0, w0, #0x10
  91fda4: 93407c00     	sxtw	x0, w0
  91fda8: b8606821     	ldr	w1, [x1, x0]
  91fdac: d0007f22     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  91fdb0: b94c0c42     	ldr	w2, [x2, #0xc0c]
  91fdb4: b9401fe3     	ldr	w3, [sp, #0x1c]
  91fdb8: 52885500     	mov	w0, #0x42a8             // =17064
  91fdbc: 1b007c60     	mul	w0, w3, w0
  91fdc0: 93407c00     	sxtw	x0, w0
  91fdc4: 8b000040     	add	x0, x2, x0
  91fdc8: b9400400     	ldr	w0, [x0, #0x4]
  91fdcc: 6b00003f     	cmp	w1, w0
  91fdd0: 54000081     	b.ne	0x91fde0 <Scr_AddUndefined(int)+0x94>
  91fdd4: 900045e0     	adrp	x0, 0x11db000 <NAN+0x70>
  91fdd8: 111b0000     	add	w0, w0, #0x6c0
  91fddc: 941b1bc9     	bl	0xfe6d00 <Sys_Error(char*, ...)>
  91fde0: d0007f21     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  91fde4: b94c0c21     	ldr	w1, [x1, #0xc0c]
  91fde8: b9401fe2     	ldr	w2, [sp, #0x1c]
  91fdec: 52885500     	mov	w0, #0x42a8             // =17064
  91fdf0: 1b007c40     	mul	w0, w2, w0
  91fdf4: 11004000     	add	w0, w0, #0x10
  91fdf8: 93407c00     	sxtw	x0, w0
  91fdfc: b8606820     	ldr	w0, [x1, x0]
  91fe00: 11002000     	add	w0, w0, #0x8
  91fe04: 2a0003e3     	mov	w3, w0
  91fe08: d0007f21     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  91fe0c: b94c0c21     	ldr	w1, [x1, #0xc0c]
  91fe10: b9401fe2     	ldr	w2, [sp, #0x1c]
  91fe14: 52885500     	mov	w0, #0x42a8             // =17064
  91fe18: 1b007c40     	mul	w0, w2, w0
  91fe1c: 11004000     	add	w0, w0, #0x10
  91fe20: 93407c00     	sxtw	x0, w0
  91fe24: 2a0303e2     	mov	w2, w3
  91fe28: b8206822     	str	w2, [x1, x0]
  91fe2c: d0007f21     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  91fe30: b94c0c21     	ldr	w1, [x1, #0xc0c]
  91fe34: b9401fe2     	ldr	w2, [sp, #0x1c]
  91fe38: 52885500     	mov	w0, #0x42a8             // =17064
  91fe3c: 1b007c40     	mul	w0, w2, w0
  91fe40: 11004000     	add	w0, w0, #0x10
  91fe44: 93407c00     	sxtw	x0, w0
  91fe48: b8606820     	ldr	w0, [x1, x0]
  91fe4c: b9002fe0     	str	w0, [sp, #0x2c]
  91fe50: d0007f21     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  91fe54: b94c0c21     	ldr	w1, [x1, #0xc0c]
  91fe58: b9401fe2     	ldr	w2, [sp, #0x1c]
  91fe5c: 52885500     	mov	w0, #0x42a8             // =17064
  91fe60: 1b007c40     	mul	w0, w2, w0
  91fe64: 11004000     	add	w0, w0, #0x10
  91fe68: 93407c00     	sxtw	x0, w0
  91fe6c: 8b000020     	add	x0, x1, x0
  91fe70: b9400800     	ldr	w0, [x0, #0x8]
  91fe74: 11000403     	add	w3, w0, #0x1
  91fe78: d0007f21     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  91fe7c: b94c0c21     	ldr	w1, [x1, #0xc0c]
  91fe80: b9401fe2     	ldr	w2, [sp, #0x1c]
  91fe84: 52885500     	mov	w0, #0x42a8             // =17064
  91fe88: 1b007c40     	mul	w0, w2, w0
  91fe8c: 11004000     	add	w0, w0, #0x10
  91fe90: 93407c00     	sxtw	x0, w0
  91fe94: 8b000020     	add	x0, x1, x0
  91fe98: b9000803     	str	w3, [x0, #0x8]
  91fe9c: b9402fe0     	ldr	w0, [sp, #0x2c]
  91fea0: b900001f     	str	wzr, [x0]
  91fea4: d503201f     	nop
  91fea8: a8c37bfd     	ldp	x29, x30, [sp], #0x30
  91feac: d65f03c0     	ret


/tmp/owl-getfunction-guest.elf:	file format elf32-unknown

Disassembly of section .text:

009194f0 <Scr_EvalEquality(int, VariableValue*, VariableValue*)>:
  9194f0: a9bb7bfd     	stp	x29, x30, [sp, #-0x50]!
  9194f4: 910003fd     	mov	x29, sp
  9194f8: b9001fe0     	str	w0, [sp, #0x1c]
  9194fc: b9001be1     	str	w1, [sp, #0x18]
  919500: b90017e2     	str	w2, [sp, #0x14]
  919504: b9401be0     	ldr	w0, [sp, #0x18]
  919508: b9400000     	ldr	w0, [x0]
  91950c: b90043e0     	str	w0, [sp, #0x40]
  919510: b94017e0     	ldr	w0, [sp, #0x14]
  919514: b9400000     	ldr	w0, [x0]
  919518: b9003fe0     	str	w0, [sp, #0x3c]
  91951c: b94043e1     	ldr	w1, [sp, #0x40]
  919520: b9403fe0     	ldr	w0, [sp, #0x3c]
  919524: 6b00003f     	cmp	w1, w0
  919528: 540000e0     	b.eq	0x919544 <Scr_EvalEquality(int, VariableValue*, VariableValue*)+0x54>
  91952c: b9403fe4     	ldr	w4, [sp, #0x3c]
  919530: b94043e3     	ldr	w3, [sp, #0x40]
  919534: b94017e2     	ldr	w2, [sp, #0x14]
  919538: b9401be1     	ldr	w1, [sp, #0x18]
  91953c: b9401fe0     	ldr	w0, [sp, #0x1c]
  919540: 97eec748     	bl	0x4cb260 <Scr_CastWeakerPair2(int, VariableValue*, VariableValue*, int, int)>
  919544: d0007f40     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  919548: b945d800     	ldr	w0, [x0, #0x5d8]
  91954c: b9400000     	ldr	w0, [x0]
  919550: b90023e0     	str	w0, [sp, #0x20]
  919554: b9401be0     	ldr	w0, [sp, #0x18]
  919558: b9400000     	ldr	w0, [x0]
  91955c: 7100301f     	cmp	w0, #0xc
  919560: 54002bc0     	b.eq	0x919ad8 <Scr_EvalEquality(int, VariableValue*, VariableValue*)+0x5e8>
  919564: 7100301f     	cmp	w0, #0xc
  919568: 54002d8c     	b.gt	0x919b18 <Scr_EvalEquality(int, VariableValue*, VariableValue*)+0x628>
  91956c: 7100281f     	cmp	w0, #0xa
  919570: 54002960     	b.eq	0x919a9c <Scr_EvalEquality(int, VariableValue*, VariableValue*)+0x5ac>
  919574: 7100281f     	cmp	w0, #0xa
  919578: 54002d0c     	b.gt	0x919b18 <Scr_EvalEquality(int, VariableValue*, VariableValue*)+0x628>
  91957c: 71001c1f     	cmp	w0, #0x7
  919580: 54002b20     	b.eq	0x919ae4 <Scr_EvalEquality(int, VariableValue*, VariableValue*)+0x5f4>
  919584: 71001c1f     	cmp	w0, #0x7
  919588: 54002c8c     	b.gt	0x919b18 <Scr_EvalEquality(int, VariableValue*, VariableValue*)+0x628>
  91958c: 7100181f     	cmp	w0, #0x6
  919590: 540024a0     	b.eq	0x919a24 <Scr_EvalEquality(int, VariableValue*, VariableValue*)+0x534>
  919594: 7100181f     	cmp	w0, #0x6
  919598: 54002c0c     	b.gt	0x919b18 <Scr_EvalEquality(int, VariableValue*, VariableValue*)+0x628>
  91959c: 7100101f     	cmp	w0, #0x4
  9195a0: 54001ba0     	b.eq	0x919914 <Scr_EvalEquality(int, VariableValue*, VariableValue*)+0x424>
  9195a4: 7100101f     	cmp	w0, #0x4
  9195a8: 54002b8c     	b.gt	0x919b18 <Scr_EvalEquality(int, VariableValue*, VariableValue*)+0x628>
  9195ac: 71000c1f     	cmp	w0, #0x3
  9195b0: 54002b4c     	b.gt	0x919b18 <Scr_EvalEquality(int, VariableValue*, VariableValue*)+0x628>
  9195b4: 7100081f     	cmp	w0, #0x2
  9195b8: 54000aaa     	b.ge	0x91970c <Scr_EvalEquality(int, VariableValue*, VariableValue*)+0x21c>
  9195bc: 7100001f     	cmp	w0, #0x0
  9195c0: 54000080     	b.eq	0x9195d0 <Scr_EvalEquality(int, VariableValue*, VariableValue*)+0xe0>
  9195c4: 7100041f     	cmp	w0, #0x1
  9195c8: 54000120     	b.eq	0x9195ec <Scr_EvalEquality(int, VariableValue*, VariableValue*)+0xfc>
  9195cc: 14000153     	b	0x919b18 <Scr_EvalEquality(int, VariableValue*, VariableValue*)+0x628>
  9195d0: b9401be0     	ldr	w0, [sp, #0x18]
  9195d4: 528000e1     	mov	w1, #0x7                // =7
  9195d8: b9000001     	str	w1, [x0]
  9195dc: b9401be0     	ldr	w0, [sp, #0x18]
  9195e0: 52800021     	mov	w1, #0x1                // =1
  9195e4: b9000401     	str	w1, [x0, #0x4]
  9195e8: 14000151     	b	0x919b2c <Scr_EvalEquality(int, VariableValue*, VariableValue*)+0x63c>
  9195ec: b9401be0     	ldr	w0, [sp, #0x18]
  9195f0: 11001000     	add	w0, w0, #0x4
  9195f4: 2a0003e0     	mov	w0, w0
  9195f8: b9400000     	ldr	w0, [x0]
  9195fc: b9002be0     	str	w0, [sp, #0x28]
  919600: d0007f21     	adrp	x1, 0x18ff000 <_GLOBAL_OFFSET_TABLE_+0x2a98>
  919604: b946f421     	ldr	w1, [x1, #0x6f4]
  919608: b9401fe0     	ldr	w0, [sp, #0x1c]
  91960c: 53175800     	lsl	w0, w0, #9
  919610: 93407c00     	sxtw	x0, w0
  919614: b8606821     	ldr	w1, [x1, x0]
  919618: b9402be0     	ldr	w0, [sp, #0x28]
  91961c: 531d7000     	lsl	w0, w0, #3
  919620: 0b010000     	add	w0, w0, w1
  919624: 2a0003e0     	mov	w0, w0
  919628: b9400400     	ldr	w0, [x0, #0x4]
  91962c: 12001c00     	and	w0, w0, #0xff
  919630: 12001800     	and	w0, w0, #0x7f
  919634: 7100541f     	cmp	w0, #0x15
  919638: 54000260     	b.eq	0x919684 <Scr_EvalEquality(int, VariableValue*, VariableValue*)+0x194>
  91963c: d0007f21     	adrp	x1, 0x18ff000 <_GLOBAL_OFFSET_TABLE_+0x2a98>
  919640: b946f421     	ldr	w1, [x1, #0x6f4]
  919644: b9401fe0     	ldr	w0, [sp, #0x1c]
  919648: 53175800     	lsl	w0, w0, #9
  91964c: 93407c00     	sxtw	x0, w0
  919650: b8606821     	ldr	w1, [x1, x0]
  919654: b94017e0     	ldr	w0, [sp, #0x14]
  919658: 11001000     	add	w0, w0, #0x4
  91965c: 2a0003e0     	mov	w0, w0
  919660: b9400000     	ldr	w0, [x0]
  919664: 531d7000     	lsl	w0, w0, #3
  919668: 0b010000     	add	w0, w0, w1
  91966c: 2a0003e0     	mov	w0, w0
  919670: b9400400     	ldr	w0, [x0, #0x4]
  919674: 12001c00     	and	w0, w0, #0xff
  919678: 12001800     	and	w0, w0, #0x7f
  91967c: 7100541f     	cmp	w0, #0x15
  919680: 54000161     	b.ne	0x9196ac <Scr_EvalEquality(int, VariableValue*, VariableValue*)+0x1bc>
  919684: b0007f21     	adrp	x1, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  919688: b9478c21     	ldr	w1, [x1, #0x78c]
  91968c: b9401fe2     	ldr	w2, [sp, #0x1c]
  919690: 52800a80     	mov	w0, #0x54               // =84
  919694: 1b007c40     	mul	w0, w2, w0
  919698: 93407c00     	sxtw	x0, w0
  91969c: 8b000020     	add	x0, x1, x0
  9196a0: 39401800     	ldrb	w0, [x0, #0x6]
  9196a4: 7100001f     	cmp	w0, #0x0
  9196a8: 54002360     	b.eq	0x919b14 <Scr_EvalEquality(int, VariableValue*, VariableValue*)+0x624>
  9196ac: b9401be0     	ldr	w0, [sp, #0x18]
  9196b0: 528000e1     	mov	w1, #0x7                // =7
  9196b4: b9000001     	str	w1, [x0]
  9196b8: b94017e0     	ldr	w0, [sp, #0x14]
  9196bc: b9400400     	ldr	w0, [x0, #0x4]
  9196c0: b9002fe0     	str	w0, [sp, #0x2c]
  9196c4: b9402be1     	ldr	w1, [sp, #0x28]
  9196c8: b9401fe0     	ldr	w0, [sp, #0x1c]
  9196cc: 97fff49d     	bl	0x916940 <RemoveRefToObject(int, unsigned int)>
  9196d0: b94017e0     	ldr	w0, [sp, #0x14]
  9196d4: b9400400     	ldr	w0, [x0, #0x4]
  9196d8: 2a0003e1     	mov	w1, w0
  9196dc: b9401fe0     	ldr	w0, [sp, #0x1c]
  9196e0: 97fff498     	bl	0x916940 <RemoveRefToObject(int, unsigned int)>
  9196e4: b9402be1     	ldr	w1, [sp, #0x28]
  9196e8: b9402fe0     	ldr	w0, [sp, #0x2c]
  9196ec: 6b00003f     	cmp	w1, w0
  9196f0: 1a9f17e0     	cset	w0, eq
  9196f4: 12001c01     	and	w1, w0, #0xff
  9196f8: b9401be0     	ldr	w0, [sp, #0x18]
  9196fc: 11001000     	add	w0, w0, #0x4
  919700: 2a0003e0     	mov	w0, w0
  919704: b9000001     	str	w1, [x0]
  919708: 14000109     	b	0x919b2c <Scr_EvalEquality(int, VariableValue*, VariableValue*)+0x63c>
  91970c: b9401be0     	ldr	w0, [sp, #0x18]
  919710: 11001000     	add	w0, w0, #0x4
  919714: 2a0003e0     	mov	w0, w0
  919718: b9400000     	ldr	w0, [x0]
  91971c: b9002fe0     	str	w0, [sp, #0x2c]
  919720: b9401be0     	ldr	w0, [sp, #0x18]
  919724: 528000e1     	mov	w1, #0x7                // =7
  919728: b9000001     	str	w1, [x0]
  91972c: b94017e0     	ldr	w0, [sp, #0x14]
  919730: b9400400     	ldr	w0, [x0, #0x4]
  919734: b9002be0     	str	w0, [sp, #0x28]
  919738: b94023e2     	ldr	w2, [sp, #0x20]
  91973c: b9402fe1     	ldr	w1, [sp, #0x2c]
  919740: 2a0103e0     	mov	w0, w1
  919744: 531f7800     	lsl	w0, w0, #1
  919748: 0b010000     	add	w0, w0, w1
  91974c: 531d7000     	lsl	w0, w0, #3
  919750: 2a0003e1     	mov	w1, w0
  919754: 2a0203e0     	mov	w0, w2
  919758: 0b000020     	add	w0, w1, w0
  91975c: b90027e0     	str	w0, [sp, #0x24]
  919760: b94027e0     	ldr	w0, [sp, #0x24]
  919764: 12800001     	mov	w1, #-0x1               // =-1
  919768: 97e2b579     	bl	0x1c6d4c <long ghidra_atomic_add<long>(long*, long)>
  91976c: b90043e0     	str	w0, [sp, #0x40]
  919770: b94043e0     	ldr	w0, [sp, #0x40]
  919774: 51000400     	sub	w0, w0, #0x1
  919778: 12003c00     	and	w0, w0, #0xffff
  91977c: 7100001f     	cmp	w0, #0x0
  919780: 54000421     	b.ne	0x919804 <Scr_EvalEquality(int, VariableValue*, VariableValue*)+0x314>
  919784: b94027e0     	ldr	w0, [sp, #0x24]
  919788: 11000c00     	add	w0, w0, #0x3
  91978c: 2a0003e0     	mov	w0, w0
  919790: 39400000     	ldrb	w0, [x0]
  919794: 51000400     	sub	w0, w0, #0x1
  919798: 12001c00     	and	w0, w0, #0xff
  91979c: b9004be0     	str	w0, [sp, #0x48]
  9197a0: b94027e1     	ldr	w1, [sp, #0x24]
  9197a4: b9804be0     	ldrsw	x0, [sp, #0x48]
  9197a8: 8b000020     	add	x0, x1, x0
  9197ac: 39401000     	ldrb	w0, [x0, #0x4]
  9197b0: 39013fe0     	strb	w0, [sp, #0x4f]
  9197b4: 1400000b     	b	0x9197e0 <Scr_EvalEquality(int, VariableValue*, VariableValue*)+0x2f0>
  9197b8: b94027e0     	ldr	w0, [sp, #0x24]
  9197bc: 11040000     	add	w0, w0, #0x100
  9197c0: 2a0003e1     	mov	w1, w0
  9197c4: b9804be0     	ldrsw	x0, [sp, #0x48]
  9197c8: 8b000020     	add	x0, x1, x0
  9197cc: 39401000     	ldrb	w0, [x0, #0x4]
  9197d0: 39013fe0     	strb	w0, [sp, #0x4f]
  9197d4: b9404be0     	ldr	w0, [sp, #0x48]
  9197d8: 11040000     	add	w0, w0, #0x100
  9197dc: b9004be0     	str	w0, [sp, #0x48]
  9197e0: 39c13fe0     	ldrsb	w0, [sp, #0x4f]
  9197e4: 7100001f     	cmp	w0, #0x0
  9197e8: 54fffe81     	b.ne	0x9197b8 <Scr_EvalEquality(int, VariableValue*, VariableValue*)+0x2c8>
  9197ec: b9404be0     	ldr	w0, [sp, #0x48]
  9197f0: 11000400     	add	w0, w0, #0x1
  9197f4: 2a0003e2     	mov	w2, w0
  9197f8: b94027e1     	ldr	w1, [sp, #0x24]
  9197fc: b9402fe0     	ldr	w0, [sp, #0x2c]
  919800: 97efc5d0     	bl	0x50af40 <SL_FreeString(unsigned int, RefString*, unsigned int)>
  919804: b94017e0     	ldr	w0, [sp, #0x14]
  919808: 11001000     	add	w0, w0, #0x4
  91980c: 2a0003e0     	mov	w0, w0
  919810: b9400000     	ldr	w0, [x0]
  919814: b9004be0     	str	w0, [sp, #0x48]
  919818: d0007f40     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  91981c: b945d800     	ldr	w0, [x0, #0x5d8]
  919820: b9400002     	ldr	w2, [x0]
  919824: b9404be1     	ldr	w1, [sp, #0x48]
  919828: 2a0103e0     	mov	w0, w1
  91982c: 531f7800     	lsl	w0, w0, #1
  919830: 0b010000     	add	w0, w0, w1
  919834: 531d7000     	lsl	w0, w0, #3
  919838: 2a0003e1     	mov	w1, w0
  91983c: 2a0203e0     	mov	w0, w2
  919840: 0b000020     	add	w0, w1, w0
  919844: b90027e0     	str	w0, [sp, #0x24]
  919848: b94027e0     	ldr	w0, [sp, #0x24]
  91984c: 12800001     	mov	w1, #-0x1               // =-1
  919850: 97e2b53f     	bl	0x1c6d4c <long ghidra_atomic_add<long>(long*, long)>
  919854: b90043e0     	str	w0, [sp, #0x40]
  919858: b94043e0     	ldr	w0, [sp, #0x40]
  91985c: 51000400     	sub	w0, w0, #0x1
  919860: 12003c00     	and	w0, w0, #0xffff
  919864: 7100001f     	cmp	w0, #0x0
  919868: 54000421     	b.ne	0x9198ec <Scr_EvalEquality(int, VariableValue*, VariableValue*)+0x3fc>
  91986c: b94027e0     	ldr	w0, [sp, #0x24]
  919870: 11000c00     	add	w0, w0, #0x3
  919874: 2a0003e0     	mov	w0, w0
  919878: 39400000     	ldrb	w0, [x0]
  91987c: 51000400     	sub	w0, w0, #0x1
  919880: 12001c00     	and	w0, w0, #0xff
  919884: b90047e0     	str	w0, [sp, #0x44]
  919888: b94027e1     	ldr	w1, [sp, #0x24]
  91988c: b98047e0     	ldrsw	x0, [sp, #0x44]
  919890: 8b000020     	add	x0, x1, x0
  919894: 39401000     	ldrb	w0, [x0, #0x4]
  919898: 39013fe0     	strb	w0, [sp, #0x4f]
  91989c: 1400000b     	b	0x9198c8 <Scr_EvalEquality(int, VariableValue*, VariableValue*)+0x3d8>
  9198a0: b94027e0     	ldr	w0, [sp, #0x24]
  9198a4: 11040000     	add	w0, w0, #0x100
  9198a8: 2a0003e1     	mov	w1, w0
  9198ac: b98047e0     	ldrsw	x0, [sp, #0x44]
  9198b0: 8b000020     	add	x0, x1, x0
  9198b4: 39401000     	ldrb	w0, [x0, #0x4]
  9198b8: 39013fe0     	strb	w0, [sp, #0x4f]
  9198bc: b94047e0     	ldr	w0, [sp, #0x44]
  9198c0: 11040000     	add	w0, w0, #0x100
  9198c4: b90047e0     	str	w0, [sp, #0x44]
  9198c8: 39c13fe0     	ldrsb	w0, [sp, #0x4f]
  9198cc: 7100001f     	cmp	w0, #0x0
  9198d0: 54fffe81     	b.ne	0x9198a0 <Scr_EvalEquality(int, VariableValue*, VariableValue*)+0x3b0>
  9198d4: b94047e0     	ldr	w0, [sp, #0x44]
  9198d8: 11000400     	add	w0, w0, #0x1
  9198dc: 2a0003e2     	mov	w2, w0
  9198e0: b94027e1     	ldr	w1, [sp, #0x24]
  9198e4: b9404be0     	ldr	w0, [sp, #0x48]
  9198e8: 97efc596     	bl	0x50af40 <SL_FreeString(unsigned int, RefString*, unsigned int)>
  9198ec: b9402fe1     	ldr	w1, [sp, #0x2c]
  9198f0: b9402be0     	ldr	w0, [sp, #0x28]
  9198f4: 6b00003f     	cmp	w1, w0
  9198f8: 1a9f17e0     	cset	w0, eq
  9198fc: 12001c01     	and	w1, w0, #0xff
  919900: b9401be0     	ldr	w0, [sp, #0x18]
  919904: 11001000     	add	w0, w0, #0x4
  919908: 2a0003e0     	mov	w0, w0
  91990c: b9000001     	str	w1, [x0]
  919910: 14000087     	b	0x919b2c <Scr_EvalEquality(int, VariableValue*, VariableValue*)+0x63c>
  919914: b9401be0     	ldr	w0, [sp, #0x18]
  919918: 11001000     	add	w0, w0, #0x4
  91991c: 2a0003e0     	mov	w0, w0
  919920: b9400000     	ldr	w0, [x0]
  919924: b90037e0     	str	w0, [sp, #0x34]
  919928: b9401be0     	ldr	w0, [sp, #0x18]
  91992c: 528000e1     	mov	w1, #0x7                // =7
  919930: b9000001     	str	w1, [x0]
  919934: b94017e0     	ldr	w0, [sp, #0x14]
  919938: 11001000     	add	w0, w0, #0x4
  91993c: 2a0003e0     	mov	w0, w0
  919940: b9400000     	ldr	w0, [x0]
  919944: b90033e0     	str	w0, [sp, #0x30]
  919948: b94037e0     	ldr	w0, [sp, #0x34]
  91994c: bd40001e     	ldr	s30, [x0]
  919950: b94033e0     	ldr	w0, [sp, #0x30]
  919954: bd40001f     	ldr	s31, [x0]
  919958: 1e3f23c0     	fcmp	s30, s31
  91995c: 54000301     	b.ne	0x9199bc <Scr_EvalEquality(int, VariableValue*, VariableValue*)+0x4cc>
  919960: b94037e0     	ldr	w0, [sp, #0x34]
  919964: 11001000     	add	w0, w0, #0x4
  919968: 2a0003e0     	mov	w0, w0
  91996c: bd40001e     	ldr	s30, [x0]
  919970: b94033e0     	ldr	w0, [sp, #0x30]
  919974: 11001000     	add	w0, w0, #0x4
  919978: 2a0003e0     	mov	w0, w0
  91997c: bd40001f     	ldr	s31, [x0]
  919980: 1e3f23c0     	fcmp	s30, s31
  919984: 540001c1     	b.ne	0x9199bc <Scr_EvalEquality(int, VariableValue*, VariableValue*)+0x4cc>
  919988: b94037e0     	ldr	w0, [sp, #0x34]
  91998c: 11002000     	add	w0, w0, #0x8
  919990: 2a0003e0     	mov	w0, w0
  919994: bd40001e     	ldr	s30, [x0]
  919998: b94033e0     	ldr	w0, [sp, #0x30]
  91999c: 11002000     	add	w0, w0, #0x8
  9199a0: 2a0003e0     	mov	w0, w0
  9199a4: bd40001f     	ldr	s31, [x0]
  9199a8: 1e3f23c0     	fcmp	s30, s31
  9199ac: 54000081     	b.ne	0x9199bc <Scr_EvalEquality(int, VariableValue*, VariableValue*)+0x4cc>
  9199b0: 52800020     	mov	w0, #0x1                // =1
  9199b4: b90043e0     	str	w0, [sp, #0x40]
  9199b8: 14000002     	b	0x9199c0 <Scr_EvalEquality(int, VariableValue*, VariableValue*)+0x4d0>
  9199bc: b90043ff     	str	wzr, [sp, #0x40]
  9199c0: b94037e0     	ldr	w0, [sp, #0x34]
  9199c4: 51000400     	sub	w0, w0, #0x1
  9199c8: 2a0003e0     	mov	w0, w0
  9199cc: 39c00000     	ldrsb	w0, [x0]
  9199d0: 7100001f     	cmp	w0, #0x0
  9199d4: 54000061     	b.ne	0x9199e0 <Scr_EvalEquality(int, VariableValue*, VariableValue*)+0x4f0>
  9199d8: b94037e0     	ldr	w0, [sp, #0x34]
  9199dc: 97e9ea82     	bl	0x3943e4 <RemoveRefToVector(float*)>
  9199e0: b94017e0     	ldr	w0, [sp, #0x14]
  9199e4: 11001000     	add	w0, w0, #0x4
  9199e8: 2a0003e0     	mov	w0, w0
  9199ec: b9400000     	ldr	w0, [x0]
  9199f0: b90037e0     	str	w0, [sp, #0x34]
  9199f4: b94037e0     	ldr	w0, [sp, #0x34]
  9199f8: 51000400     	sub	w0, w0, #0x1
  9199fc: 2a0003e0     	mov	w0, w0
  919a00: 39c00000     	ldrsb	w0, [x0]
  919a04: 7100001f     	cmp	w0, #0x0
  919a08: 54000061     	b.ne	0x919a14 <Scr_EvalEquality(int, VariableValue*, VariableValue*)+0x524>
  919a0c: b94037e0     	ldr	w0, [sp, #0x34]
  919a10: 97e9ea75     	bl	0x3943e4 <RemoveRefToVector(float*)>
  919a14: b9401be0     	ldr	w0, [sp, #0x18]
  919a18: b94043e1     	ldr	w1, [sp, #0x40]
  919a1c: b9000401     	str	w1, [x0, #0x4]
  919a20: 14000043     	b	0x919b2c <Scr_EvalEquality(int, VariableValue*, VariableValue*)+0x63c>
  919a24: b9401be0     	ldr	w0, [sp, #0x18]
  919a28: 528000e1     	mov	w1, #0x7                // =7
  919a2c: b9000001     	str	w1, [x0]
  919a30: b9401be0     	ldr	w0, [sp, #0x18]
  919a34: 11001000     	add	w0, w0, #0x4
  919a38: 2a0003e0     	mov	w0, w0
  919a3c: bd40001e     	ldr	s30, [x0]
  919a40: b94017e0     	ldr	w0, [sp, #0x14]
  919a44: 11001000     	add	w0, w0, #0x4
  919a48: 2a0003e0     	mov	w0, w0
  919a4c: bd40001f     	ldr	s31, [x0]
  919a50: 1e3f3bdf     	fsub	s31, s30, s31
  919a54: 1e2043e0     	fmov	s0, s31
  919a58: 97e335b2     	bl	0x1e7120 <fabsf(float)>
  919a5c: bd003be0     	str	s0, [sp, #0x38]
  919a60: 90007f20     	adrp	x0, 0x18fd000 <_GLOBAL_OFFSET_TABLE_+0xa98>
  919a64: b944cc00     	ldr	w0, [x0, #0x4cc]
  919a68: 2a0003e0     	mov	w0, w0
  919a6c: bd40001f     	ldr	s31, [x0]
  919a70: bd403bfe     	ldr	s30, [sp, #0x38]
  919a74: 1e3f23d0     	fcmpe	s30, s31
  919a78: 5400004a     	b.ge	0x919a80 <Scr_EvalEquality(int, VariableValue*, VariableValue*)+0x590>
  919a7c: 14000004     	b	0x919a8c <Scr_EvalEquality(int, VariableValue*, VariableValue*)+0x59c>
  919a80: b9401be0     	ldr	w0, [sp, #0x18]
  919a84: b900041f     	str	wzr, [x0, #0x4]
  919a88: 14000029     	b	0x919b2c <Scr_EvalEquality(int, VariableValue*, VariableValue*)+0x63c>
  919a8c: b9401be0     	ldr	w0, [sp, #0x18]
  919a90: 52800021     	mov	w1, #0x1                // =1
  919a94: b9000401     	str	w1, [x0, #0x4]
  919a98: 14000025     	b	0x919b2c <Scr_EvalEquality(int, VariableValue*, VariableValue*)+0x63c>
  919a9c: b9401be0     	ldr	w0, [sp, #0x18]
  919aa0: 528000e1     	mov	w1, #0x7                // =7
  919aa4: b9000001     	str	w1, [x0]
  919aa8: b9401be0     	ldr	w0, [sp, #0x18]
  919aac: b9400401     	ldr	w1, [x0, #0x4]
  919ab0: b94017e0     	ldr	w0, [sp, #0x14]
  919ab4: b9400400     	ldr	w0, [x0, #0x4]
  919ab8: 6b00003f     	cmp	w1, w0
  919abc: 1a9f17e0     	cset	w0, eq
  919ac0: 12001c01     	and	w1, w0, #0xff
  919ac4: b9401be0     	ldr	w0, [sp, #0x18]
  919ac8: 11001000     	add	w0, w0, #0x4
  919acc: 2a0003e0     	mov	w0, w0
  919ad0: b9000001     	str	w1, [x0]
  919ad4: 14000016     	b	0x919b2c <Scr_EvalEquality(int, VariableValue*, VariableValue*)+0x63c>
  919ad8: b9401be0     	ldr	w0, [sp, #0x18]
  919adc: 528000e1     	mov	w1, #0x7                // =7
  919ae0: b9000001     	str	w1, [x0]
  919ae4: b9401be0     	ldr	w0, [sp, #0x18]
  919ae8: b9400401     	ldr	w1, [x0, #0x4]
  919aec: b94017e0     	ldr	w0, [sp, #0x14]
  919af0: b9400400     	ldr	w0, [x0, #0x4]
  919af4: 6b00003f     	cmp	w1, w0
  919af8: 1a9f17e0     	cset	w0, eq
  919afc: 12001c01     	and	w1, w0, #0xff
  919b00: b9401be0     	ldr	w0, [sp, #0x18]
  919b04: 11001000     	add	w0, w0, #0x4
  919b08: 2a0003e0     	mov	w0, w0
  919b0c: b9000001     	str	w1, [x0]
  919b10: 14000007     	b	0x919b2c <Scr_EvalEquality(int, VariableValue*, VariableValue*)+0x63c>
  919b14: d503201f     	nop
  919b18: b94017e2     	ldr	w2, [sp, #0x14]
  919b1c: b9401be1     	ldr	w1, [sp, #0x18]
  919b20: b9401fe0     	ldr	w0, [sp, #0x1c]
  919b24: 94000f53     	bl	0x91d870 <Scr_UnmatchingTypesError(int, VariableValue*, VariableValue*)>
  919b28: d503201f     	nop
  919b2c: a8c57bfd     	ldp	x29, x30, [sp], #0x50
  919b30: d65f03c0     	ret


/tmp/owl-getfunction-guest.elf:	file format elf32-unknown

Disassembly of section .text:

00921ab8 <Scr_GetConstString(int, unsigned int)>:
  921ab8: a9bd7bfd     	stp	x29, x30, [sp, #-0x30]!
  921abc: 910003fd     	mov	x29, sp
  921ac0: b9001fe0     	str	w0, [sp, #0x1c]
  921ac4: b9001be1     	str	w1, [sp, #0x18]
  921ac8: 90007f21     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  921acc: b94c0c21     	ldr	w1, [x1, #0xc0c]
  921ad0: b9401fe2     	ldr	w2, [sp, #0x1c]
  921ad4: 52885500     	mov	w0, #0x42a8             // =17064
  921ad8: 1b007c40     	mul	w0, w2, w0
  921adc: 11004000     	add	w0, w0, #0x10
  921ae0: 93407c00     	sxtw	x0, w0
  921ae4: 8b000020     	add	x0, x1, x0
  921ae8: b9400c00     	ldr	w0, [x0, #0xc]
  921aec: b9401be1     	ldr	w1, [sp, #0x18]
  921af0: 6b00003f     	cmp	w1, w0
  921af4: 54000622     	b.hs	0x921bb8 <Scr_GetConstString(int, unsigned int)+0x100>
  921af8: 90007f21     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  921afc: b94c0c21     	ldr	w1, [x1, #0xc0c]
  921b00: b9401fe2     	ldr	w2, [sp, #0x1c]
  921b04: 52885500     	mov	w0, #0x42a8             // =17064
  921b08: 1b007c40     	mul	w0, w2, w0
  921b0c: 11004000     	add	w0, w0, #0x10
  921b10: 93407c00     	sxtw	x0, w0
  921b14: b8606820     	ldr	w0, [x1, x0]
  921b18: b9002fe0     	str	w0, [sp, #0x2c]
  921b1c: b9401be1     	ldr	w1, [sp, #0x18]
  921b20: 52800000     	mov	w0, #0x0                // =0
  921b24: 4b010000     	sub	w0, w0, w1
  921b28: 531d7000     	lsl	w0, w0, #3
  921b2c: 2a0003e1     	mov	w1, w0
  921b30: b9402fe0     	ldr	w0, [sp, #0x2c]
  921b34: 0b010000     	add	w0, w0, w1
  921b38: 2a0003e0     	mov	w0, w0
  921b3c: 2a0003e1     	mov	w1, w0
  921b40: b9401fe0     	ldr	w0, [sp, #0x1c]
  921b44: 97ffd6da     	bl	0x9176ac <Scr_CastString(int, VariableValue*)>
  921b48: 3900afe0     	strb	w0, [sp, #0x2b]
  921b4c: 3940afe0     	ldrb	w0, [sp, #0x2b]
  921b50: 12000000     	and	w0, w0, #0x1
  921b54: 7100001f     	cmp	w0, #0x0
  921b58: 54000160     	b.eq	0x921b84 <Scr_GetConstString(int, unsigned int)+0xcc>
  921b5c: b9401be1     	ldr	w1, [sp, #0x18]
  921b60: 52800000     	mov	w0, #0x0                // =0
  921b64: 4b010000     	sub	w0, w0, w1
  921b68: 531d7000     	lsl	w0, w0, #3
  921b6c: 2a0003e1     	mov	w1, w0
  921b70: b9402fe0     	ldr	w0, [sp, #0x2c]
  921b74: 0b010000     	add	w0, w0, w1
  921b78: 2a0003e0     	mov	w0, w0
  921b7c: b9400400     	ldr	w0, [x0, #0x4]
  921b80: 14000024     	b	0x921c10 <Scr_GetConstString(int, unsigned int)+0x158>
  921b84: b9401be0     	ldr	w0, [sp, #0x18]
  921b88: 11000400     	add	w0, w0, #0x1
  921b8c: 2a0003e3     	mov	w3, w0
  921b90: b0007ee1     	adrp	x1, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  921b94: b9478c21     	ldr	w1, [x1, #0x78c]
  921b98: b9401fe2     	ldr	w2, [sp, #0x1c]
  921b9c: 52800a80     	mov	w0, #0x54               // =84
  921ba0: 1b007c40     	mul	w0, w2, w0
  921ba4: 93407c00     	sxtw	x0, w0
  921ba8: 8b000020     	add	x0, x1, x0
  921bac: b9000c03     	str	w3, [x0, #0xc]
  921bb0: b9401fe0     	ldr	w0, [sp, #0x1c]
  921bb4: 97eeb10f     	bl	0x4cdff0 <Scr_ErrorInternal(int)>
  921bb8: b9401be0     	ldr	w0, [sp, #0x18]
  921bbc: 11000400     	add	w0, w0, #0x1
  921bc0: 2a0003e1     	mov	w1, w0
  921bc4: d00045c0     	adrp	x0, 0x11db000 <NAN+0x70>
  921bc8: 111d4000     	add	w0, w0, #0x750
  921bcc: 94171087     	bl	0xee5de8 <va(char*, ...)>
  921bd0: b90027e0     	str	w0, [sp, #0x24]
  921bd4: b94027e1     	ldr	w1, [sp, #0x24]
  921bd8: b9401fe0     	ldr	w0, [sp, #0x1c]
  921bdc: 97eee57a     	bl	0x4db1c4 <Scr_SetErrorMessage(int, char*)>
  921be0: 90007f21     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  921be4: b94c0c21     	ldr	w1, [x1, #0xc0c]
  921be8: b9401fe2     	ldr	w2, [sp, #0x1c]
  921bec: 52885500     	mov	w0, #0x42a8             // =17064
  921bf0: 1b007c40     	mul	w0, w2, w0
  921bf4: 11004000     	add	w0, w0, #0x10
  921bf8: 93407c00     	sxtw	x0, w0
  921bfc: 8b000020     	add	x0, x1, x0
  921c00: 3900181f     	strb	wzr, [x0, #0x6]
  921c04: b9401fe0     	ldr	w0, [sp, #0x1c]
  921c08: 97eeb0fa     	bl	0x4cdff0 <Scr_ErrorInternal(int)>
  921c0c: 52800000     	mov	w0, #0x0                // =0
  921c10: a8c37bfd     	ldp	x29, x30, [sp], #0x30
  921c14: d65f03c0     	ret


/tmp/owl-getfunction-guest.elf:	file format elf32-unknown

Disassembly of section .text:

0090869c <scrcustom_cat(char*, int, char const*)>:
  90869c: a9bd7bfd     	stp	x29, x30, [sp, #-0x30]!
  9086a0: 910003fd     	mov	x29, sp
  9086a4: b9001fe0     	str	w0, [sp, #0x1c]
  9086a8: b9001be1     	str	w1, [sp, #0x18]
  9086ac: b90017e2     	str	w2, [sp, #0x14]
  9086b0: b9401fe0     	ldr	w0, [sp, #0x1c]
  9086b4: 97ffffe9     	bl	0x908658 <scrcustom_len(char const*)>
  9086b8: b9002fe0     	str	w0, [sp, #0x2c]
  9086bc: 1400000f     	b	0x9086f8 <scrcustom_cat(char*, int, char const*)+0x5c>
  9086c0: b94017e0     	ldr	w0, [sp, #0x14]
  9086c4: 11000401     	add	w1, w0, #0x1
  9086c8: b90017e1     	str	w1, [sp, #0x14]
  9086cc: 39c00002     	ldrsb	w2, [x0]
  9086d0: b9401fe3     	ldr	w3, [sp, #0x1c]
  9086d4: b9402fe0     	ldr	w0, [sp, #0x2c]
  9086d8: 11000401     	add	w1, w0, #0x1
  9086dc: b9002fe1     	str	w1, [sp, #0x2c]
  9086e0: 2a0003e1     	mov	w1, w0
  9086e4: 2a0303e0     	mov	w0, w3
  9086e8: 0b000020     	add	w0, w1, w0
  9086ec: 2a0003e0     	mov	w0, w0
  9086f0: 2a0203e1     	mov	w1, w2
  9086f4: 39000001     	strb	w1, [x0]
  9086f8: b94017e0     	ldr	w0, [sp, #0x14]
  9086fc: 39c00000     	ldrsb	w0, [x0]
  908700: 7100001f     	cmp	w0, #0x0
  908704: 540000c0     	b.eq	0x90871c <scrcustom_cat(char*, int, char const*)+0x80>
  908708: b9401be0     	ldr	w0, [sp, #0x18]
  90870c: 51000400     	sub	w0, w0, #0x1
  908710: b9402fe1     	ldr	w1, [sp, #0x2c]
  908714: 6b00003f     	cmp	w1, w0
  908718: 54fffd4b     	b.lt	0x9086c0 <scrcustom_cat(char*, int, char const*)+0x24>
  90871c: b9402fe0     	ldr	w0, [sp, #0x2c]
  908720: b9401fe1     	ldr	w1, [sp, #0x1c]
  908724: 0b000020     	add	w0, w1, w0
  908728: 2a0003e0     	mov	w0, w0
  90872c: 3900001f     	strb	wzr, [x0]
  908730: d503201f     	nop
  908734: a8c37bfd     	ldp	x29, x30, [sp], #0x30
  908738: d65f03c0     	ret


/tmp/owl-getfunction-guest.elf:	file format elf32-unknown

Disassembly of section .text:

009084f0 <scrcustom_lower(char)>:
  9084f0: d10043ff     	sub	sp, sp, #0x10
  9084f4: 39003fe0     	strb	w0, [sp, #0xf]
  9084f8: 39c03fe0     	ldrsb	w0, [sp, #0xf]
  9084fc: 7101001f     	cmp	w0, #0x40
  908500: 5400010d     	b.le	0x908520 <scrcustom_lower(char)+0x30>
  908504: 39c03fe0     	ldrsb	w0, [sp, #0xf]
  908508: 7101681f     	cmp	w0, #0x5a
  90850c: 540000ac     	b.gt	0x908520 <scrcustom_lower(char)+0x30>
  908510: 39403fe0     	ldrb	w0, [sp, #0xf]
  908514: 11008000     	add	w0, w0, #0x20
  908518: 13001c00     	sxtb	w0, w0
  90851c: 14000002     	b	0x908524 <scrcustom_lower(char)+0x34>
  908520: 39c03fe0     	ldrsb	w0, [sp, #0xf]
  908524: 910043ff     	add	sp, sp, #0x10
  908528: d65f03c0     	ret


/tmp/owl-getfunction-guest.elf:	file format elf32-unknown

Disassembly of section .text:

009085e4 <scrcustom_equals(char const*, char const*)>:
  9085e4: d10043ff     	sub	sp, sp, #0x10
  9085e8: b9000fe0     	str	w0, [sp, #0xc]
  9085ec: b9000be1     	str	w1, [sp, #0x8]
  9085f0: 14000007     	b	0x90860c <scrcustom_equals(char const*, char const*)+0x28>
  9085f4: b9400fe0     	ldr	w0, [sp, #0xc]
  9085f8: 11000400     	add	w0, w0, #0x1
  9085fc: b9000fe0     	str	w0, [sp, #0xc]
  908600: b9400be0     	ldr	w0, [sp, #0x8]
  908604: 11000400     	add	w0, w0, #0x1
  908608: b9000be0     	str	w0, [sp, #0x8]
  90860c: b9400fe0     	ldr	w0, [sp, #0xc]
  908610: 39c00000     	ldrsb	w0, [x0]
  908614: 7100001f     	cmp	w0, #0x0
  908618: 540000e0     	b.eq	0x908634 <scrcustom_equals(char const*, char const*)+0x50>
  90861c: b9400fe0     	ldr	w0, [sp, #0xc]
  908620: 39c00001     	ldrsb	w1, [x0]
  908624: b9400be0     	ldr	w0, [sp, #0x8]
  908628: 39c00000     	ldrsb	w0, [x0]
  90862c: 6b00003f     	cmp	w1, w0
  908630: 54fffe20     	b.eq	0x9085f4 <scrcustom_equals(char const*, char const*)+0x10>
  908634: b9400fe0     	ldr	w0, [sp, #0xc]
  908638: 39c00001     	ldrsb	w1, [x0]
  90863c: b9400be0     	ldr	w0, [sp, #0x8]
  908640: 39c00000     	ldrsb	w0, [x0]
  908644: 6b00003f     	cmp	w1, w0
  908648: 1a9f17e0     	cset	w0, eq
  90864c: 12001c00     	and	w0, w0, #0xff
  908650: 910043ff     	add	sp, sp, #0x10
  908654: d65f03c0     	ret


/tmp/owl-getfunction-guest.elf:	file format elf32-unknown

Disassembly of section .text:

0090852c <scrcustom_iequals(char const*, char const*)>:
  90852c: a9bd7bfd     	stp	x29, x30, [sp, #-0x30]!
  908530: 910003fd     	mov	x29, sp
  908534: f9000bf3     	str	x19, [sp, #0x10]
  908538: b9002fe0     	str	w0, [sp, #0x2c]
  90853c: b9002be1     	str	w1, [sp, #0x28]
  908540: 14000017     	b	0x90859c <scrcustom_iequals(char const*, char const*)+0x70>
  908544: b9402fe0     	ldr	w0, [sp, #0x2c]
  908548: 39c00000     	ldrsb	w0, [x0]
  90854c: 97ffffe9     	bl	0x9084f0 <scrcustom_lower(char)>
  908550: 13001c13     	sxtb	w19, w0
  908554: b9402be0     	ldr	w0, [sp, #0x28]
  908558: 39c00000     	ldrsb	w0, [x0]
  90855c: 97ffffe5     	bl	0x9084f0 <scrcustom_lower(char)>
  908560: 13001c00     	sxtb	w0, w0
  908564: 6b00027f     	cmp	w19, w0
  908568: 1a9f07e0     	cset	w0, ne
  90856c: 12001c00     	and	w0, w0, #0xff
  908570: 12000000     	and	w0, w0, #0x1
  908574: 7100001f     	cmp	w0, #0x0
  908578: 54000060     	b.eq	0x908584 <scrcustom_iequals(char const*, char const*)+0x58>
  90857c: 52800000     	mov	w0, #0x0                // =0
  908580: 14000016     	b	0x9085d8 <scrcustom_iequals(char const*, char const*)+0xac>
  908584: b9402fe0     	ldr	w0, [sp, #0x2c]
  908588: 11000400     	add	w0, w0, #0x1
  90858c: b9002fe0     	str	w0, [sp, #0x2c]
  908590: b9402be0     	ldr	w0, [sp, #0x28]
  908594: 11000400     	add	w0, w0, #0x1
  908598: b9002be0     	str	w0, [sp, #0x28]
  90859c: b9402fe0     	ldr	w0, [sp, #0x2c]
  9085a0: 39c00000     	ldrsb	w0, [x0]
  9085a4: 7100001f     	cmp	w0, #0x0
  9085a8: 540000a0     	b.eq	0x9085bc <scrcustom_iequals(char const*, char const*)+0x90>
  9085ac: b9402be0     	ldr	w0, [sp, #0x28]
  9085b0: 39c00000     	ldrsb	w0, [x0]
  9085b4: 7100001f     	cmp	w0, #0x0
  9085b8: 54fffc61     	b.ne	0x908544 <scrcustom_iequals(char const*, char const*)+0x18>
  9085bc: b9402fe0     	ldr	w0, [sp, #0x2c]
  9085c0: 39c00001     	ldrsb	w1, [x0]
  9085c4: b9402be0     	ldr	w0, [sp, #0x28]
  9085c8: 39c00000     	ldrsb	w0, [x0]
  9085cc: 6b00003f     	cmp	w1, w0
  9085d0: 1a9f17e0     	cset	w0, eq
  9085d4: 12001c00     	and	w0, w0, #0xff
  9085d8: f9400bf3     	ldr	x19, [sp, #0x10]
  9085dc: a8c37bfd     	ldp	x29, x30, [sp], #0x30
  9085e0: d65f03c0     	ret


/tmp/owl-getfunction-guest.elf:	file format elf32-unknown

Disassembly of section .text:

0090aec0 <scrpluto_addFunction(int, unsigned char*)>:
  90aec0: a9be7bfd     	stp	x29, x30, [sp, #-0x20]!
  90aec4: 910003fd     	mov	x29, sp
  90aec8: b9001fe0     	str	w0, [sp, #0x1c]
  90aecc: b9001be1     	str	w1, [sp, #0x18]
  90aed0: f0007fc1     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  90aed4: b94c0c21     	ldr	w1, [x1, #0xc0c]
  90aed8: b9401fe2     	ldr	w2, [sp, #0x1c]
  90aedc: 52885500     	mov	w0, #0x42a8             // =17064
  90aee0: 1b007c40     	mul	w0, w2, w0
  90aee4: 11004000     	add	w0, w0, #0x10
  90aee8: 93407c00     	sxtw	x0, w0
  90aeec: 8b000020     	add	x0, x1, x0
  90aef0: b9400c00     	ldr	w0, [x0, #0xc]
  90aef4: 7100001f     	cmp	w0, #0x0
  90aef8: 54000060     	b.eq	0x90af04 <scrpluto_addFunction(int, unsigned char*)+0x44>
  90aefc: b9401fe0     	ldr	w0, [sp, #0x1c]
  90af00: 940056b4     	bl	0x9209d0 <Scr_ClearOutParams(int)>
  90af04: f0007fc1     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  90af08: b94c0c21     	ldr	w1, [x1, #0xc0c]
  90af0c: b9401fe2     	ldr	w2, [sp, #0x1c]
  90af10: 52885500     	mov	w0, #0x42a8             // =17064
  90af14: 1b007c40     	mul	w0, w2, w0
  90af18: 11004000     	add	w0, w0, #0x10
  90af1c: 93407c00     	sxtw	x0, w0
  90af20: b8606821     	ldr	w1, [x1, x0]
  90af24: f0007fc2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  90af28: b94c0c42     	ldr	w2, [x2, #0xc0c]
  90af2c: b9401fe3     	ldr	w3, [sp, #0x1c]
  90af30: 52885500     	mov	w0, #0x42a8             // =17064
  90af34: 1b007c60     	mul	w0, w3, w0
  90af38: 93407c00     	sxtw	x0, w0
  90af3c: 8b000040     	add	x0, x2, x0
  90af40: b9400400     	ldr	w0, [x0, #0x4]
  90af44: 6b00003f     	cmp	w1, w0
  90af48: 54000081     	b.ne	0x90af58 <scrpluto_addFunction(int, unsigned char*)+0x98>
  90af4c: 90004680     	adrp	x0, 0x11da000 <NAN+0x258>
  90af50: 112a4000     	add	w0, w0, #0xa90
  90af54: 941b6f6b     	bl	0xfe6d00 <Sys_Error(char*, ...)>
  90af58: f0007fc1     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  90af5c: b94c0c21     	ldr	w1, [x1, #0xc0c]
  90af60: b9401fe2     	ldr	w2, [sp, #0x1c]
  90af64: 52885500     	mov	w0, #0x42a8             // =17064
  90af68: 1b007c40     	mul	w0, w2, w0
  90af6c: 11004000     	add	w0, w0, #0x10
  90af70: 93407c00     	sxtw	x0, w0
  90af74: b8606820     	ldr	w0, [x1, x0]
  90af78: 11002000     	add	w0, w0, #0x8
  90af7c: 2a0003e3     	mov	w3, w0
  90af80: f0007fc1     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  90af84: b94c0c21     	ldr	w1, [x1, #0xc0c]
  90af88: b9401fe2     	ldr	w2, [sp, #0x1c]
  90af8c: 52885500     	mov	w0, #0x42a8             // =17064
  90af90: 1b007c40     	mul	w0, w2, w0
  90af94: 11004000     	add	w0, w0, #0x10
  90af98: 93407c00     	sxtw	x0, w0
  90af9c: 2a0303e2     	mov	w2, w3
  90afa0: b8206822     	str	w2, [x1, x0]
  90afa4: f0007fc1     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  90afa8: b94c0c21     	ldr	w1, [x1, #0xc0c]
  90afac: b9401fe2     	ldr	w2, [sp, #0x1c]
  90afb0: 52885500     	mov	w0, #0x42a8             // =17064
  90afb4: 1b007c40     	mul	w0, w2, w0
  90afb8: 11004000     	add	w0, w0, #0x10
  90afbc: 93407c00     	sxtw	x0, w0
  90afc0: 8b000020     	add	x0, x1, x0
  90afc4: b9400800     	ldr	w0, [x0, #0x8]
  90afc8: 11000403     	add	w3, w0, #0x1
  90afcc: f0007fc1     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  90afd0: b94c0c21     	ldr	w1, [x1, #0xc0c]
  90afd4: b9401fe2     	ldr	w2, [sp, #0x1c]
  90afd8: 52885500     	mov	w0, #0x42a8             // =17064
  90afdc: 1b007c40     	mul	w0, w2, w0
  90afe0: 11004000     	add	w0, w0, #0x10
  90afe4: 93407c00     	sxtw	x0, w0
  90afe8: 8b000020     	add	x0, x1, x0
  90afec: b9000803     	str	w3, [x0, #0x8]
  90aff0: f0007fc1     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  90aff4: b94c0c21     	ldr	w1, [x1, #0xc0c]
  90aff8: b9401fe2     	ldr	w2, [sp, #0x1c]
  90affc: 52885500     	mov	w0, #0x42a8             // =17064
  90b000: 1b007c40     	mul	w0, w2, w0
  90b004: 11004000     	add	w0, w0, #0x10
  90b008: 93407c00     	sxtw	x0, w0
  90b00c: b8606820     	ldr	w0, [x1, x0]
  90b010: 52800141     	mov	w1, #0xa                // =10
  90b014: b9000001     	str	w1, [x0]
  90b018: d0007fc1     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  90b01c: b94c0c21     	ldr	w1, [x1, #0xc0c]
  90b020: b9401fe2     	ldr	w2, [sp, #0x1c]
  90b024: 52885500     	mov	w0, #0x42a8             // =17064
  90b028: 1b007c40     	mul	w0, w2, w0
  90b02c: 11004000     	add	w0, w0, #0x10
  90b030: 93407c00     	sxtw	x0, w0
  90b034: b8606820     	ldr	w0, [x1, x0]
  90b038: b9401be1     	ldr	w1, [sp, #0x18]
  90b03c: b9000401     	str	w1, [x0, #0x4]
  90b040: d503201f     	nop
  90b044: a8c27bfd     	ldp	x29, x30, [sp], #0x20
  90b048: d65f03c0     	ret


/tmp/owl-getfunction-guest.elf:	file format elf32-unknown

Disassembly of section .text:

0090b540 <scrpluto_getFunction(int)>:
  90b540: a9ac7bfd     	stp	x29, x30, [sp, #-0x140]!
  90b544: 910003fd     	mov	x29, sp
  90b548: b9001fe0     	str	w0, [sp, #0x1c]
  90b54c: 52800001     	mov	w1, #0x0                // =0
  90b550: b9401fe0     	ldr	w0, [sp, #0x1c]
  90b554: 94005d1b     	bl	0x9229c0 <Scr_GetString(int, unsigned int)>
  90b558: 2a0003e1     	mov	w1, w0
  90b55c: 9102a3e0     	add	x0, sp, #0xa8
  90b560: 2a0103e2     	mov	w2, w1
  90b564: 52801001     	mov	w1, #0x80               // =128
  90b568: 97fff475     	bl	0x90873c <scrcustom_canonicalPath(char*, int, char const*)>
  90b56c: 52800021     	mov	w1, #0x1                // =1
  90b570: b9401fe0     	ldr	w0, [sp, #0x1c]
  90b574: 94005d13     	bl	0x9229c0 <Scr_GetString(int, unsigned int)>
  90b578: b90133e0     	str	w0, [sp, #0x130]
  90b57c: b9013fff     	str	wzr, [sp, #0x13c]
  90b580: 14000058     	b	0x90b6e0 <scrpluto_getFunction(int)+0x1a0>
  90b584: 90007fc2     	adrp	x2, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  90b588: b9413442     	ldr	w2, [x2, #0x134]
  90b58c: b9413fe1     	ldr	w1, [sp, #0x13c]
  90b590: b9401fe3     	ldr	w3, [sp, #0x1c]
  90b594: 2a0103e0     	mov	w0, w1
  90b598: 531e7400     	lsl	w0, w0, #2
  90b59c: 0b010000     	add	w0, w0, w1
  90b5a0: 531d7000     	lsl	w0, w0, #3
  90b5a4: 5289c401     	mov	w1, #0x4e20             // =20000
  90b5a8: 1b017c61     	mul	w1, w3, w1
  90b5ac: 0b010000     	add	w0, w0, w1
  90b5b0: 93407c00     	sxtw	x0, w0
  90b5b4: b8606840     	ldr	w0, [x2, x0]
  90b5b8: b9012fe0     	str	w0, [sp, #0x12c]
  90b5bc: b9412fe0     	ldr	w0, [sp, #0x12c]
  90b5c0: 7100001f     	cmp	w0, #0x0
  90b5c4: 54000820     	b.eq	0x90b6c8 <scrpluto_getFunction(int)+0x188>
  90b5c8: b9412fe0     	ldr	w0, [sp, #0x12c]
  90b5cc: 79406000     	ldrh	w0, [x0, #0x30]
  90b5d0: 2a0003e1     	mov	w1, w0
  90b5d4: b9412fe0     	ldr	w0, [sp, #0x12c]
  90b5d8: 97fff4f2     	bl	0x9089a0 <scrcustom_objString(GSC_OBJ const*, unsigned int)>
  90b5dc: 2a0003e1     	mov	w1, w0
  90b5e0: 9100a3e0     	add	x0, sp, #0x28
  90b5e4: 2a0103e2     	mov	w2, w1
  90b5e8: 52801001     	mov	w1, #0x80               // =128
  90b5ec: 97fff454     	bl	0x90873c <scrcustom_canonicalPath(char*, int, char const*)>
  90b5f0: 9102a3e1     	add	x1, sp, #0xa8
  90b5f4: 9100a3e0     	add	x0, sp, #0x28
  90b5f8: 97fff3fb     	bl	0x9085e4 <scrcustom_equals(char const*, char const*)>
  90b5fc: 12001c00     	and	w0, w0, #0xff
  90b600: 52000000     	eor	w0, w0, #0x1
  90b604: 12001c00     	and	w0, w0, #0xff
  90b608: 12000000     	and	w0, w0, #0x1
  90b60c: 7100001f     	cmp	w0, #0x0
  90b610: 54000601     	b.ne	0x90b6d0 <scrpluto_getFunction(int)+0x190>
  90b614: b9412fe0     	ldr	w0, [sp, #0x12c]
  90b618: b9401c00     	ldr	w0, [x0, #0x1c]
  90b61c: b9412fe1     	ldr	w1, [sp, #0x12c]
  90b620: 0b000020     	add	w0, w1, w0
  90b624: b9013be0     	str	w0, [sp, #0x138]
  90b628: b90137ff     	str	wzr, [sp, #0x134]
  90b62c: 14000020     	b	0x90b6ac <scrpluto_getFunction(int)+0x16c>
  90b630: b9413be0     	ldr	w0, [sp, #0x138]
  90b634: 11002000     	add	w0, w0, #0x8
  90b638: 2a0003e0     	mov	w0, w0
  90b63c: 79400000     	ldrh	w0, [x0]
  90b640: 2a0003e1     	mov	w1, w0
  90b644: b9412fe0     	ldr	w0, [sp, #0x12c]
  90b648: 97fff4d6     	bl	0x9089a0 <scrcustom_objString(GSC_OBJ const*, unsigned int)>
  90b64c: 2a0003e0     	mov	w0, w0
  90b650: b94133e1     	ldr	w1, [sp, #0x130]
  90b654: 97fff3b6     	bl	0x90852c <scrcustom_iequals(char const*, char const*)>
  90b658: 12001c00     	and	w0, w0, #0xff
  90b65c: 12000000     	and	w0, w0, #0x1
  90b660: 7100001f     	cmp	w0, #0x0
  90b664: 54000180     	b.eq	0x90b694 <scrpluto_getFunction(int)+0x154>
  90b668: b9413be0     	ldr	w0, [sp, #0x138]
  90b66c: 11001000     	add	w0, w0, #0x4
  90b670: 2a0003e0     	mov	w0, w0
  90b674: b9400000     	ldr	w0, [x0]
  90b678: b9412fe1     	ldr	w1, [sp, #0x12c]
  90b67c: 0b000020     	add	w0, w1, w0
  90b680: 2a0003e0     	mov	w0, w0
  90b684: 2a0003e1     	mov	w1, w0
  90b688: b9401fe0     	ldr	w0, [sp, #0x1c]
  90b68c: 97fffe0d     	bl	0x90aec0 <scrpluto_addFunction(int, unsigned char*)>
  90b690: 1400001f     	b	0x90b70c <scrpluto_getFunction(int)+0x1cc>
  90b694: b94137e0     	ldr	w0, [sp, #0x134]
  90b698: 11000400     	add	w0, w0, #0x1
  90b69c: b90137e0     	str	w0, [sp, #0x134]
  90b6a0: b9413be0     	ldr	w0, [sp, #0x138]
  90b6a4: 11003000     	add	w0, w0, #0xc
  90b6a8: b9013be0     	str	w0, [sp, #0x138]
  90b6ac: b9412fe0     	ldr	w0, [sp, #0x12c]
  90b6b0: 79406800     	ldrh	w0, [x0, #0x34]
  90b6b4: 2a0003e1     	mov	w1, w0
  90b6b8: b94137e0     	ldr	w0, [sp, #0x134]
  90b6bc: 6b01001f     	cmp	w0, w1
  90b6c0: 54fffb83     	b.lo	0x90b630 <scrpluto_getFunction(int)+0xf0>
  90b6c4: 14000010     	b	0x90b704 <scrpluto_getFunction(int)+0x1c4>
  90b6c8: d503201f     	nop
  90b6cc: 14000002     	b	0x90b6d4 <scrpluto_getFunction(int)+0x194>
  90b6d0: d503201f     	nop
  90b6d4: b9413fe0     	ldr	w0, [sp, #0x13c]
  90b6d8: 11000400     	add	w0, w0, #0x1
  90b6dc: b9013fe0     	str	w0, [sp, #0x13c]
  90b6e0: f0007fc1     	adrp	x1, 0x1906000 <_GLOBAL_OFFSET_TABLE_+0x9a98>
  90b6e4: b9451c21     	ldr	w1, [x1, #0x51c]
  90b6e8: b9401fe0     	ldr	w0, [sp, #0x1c]
  90b6ec: 531e7400     	lsl	w0, w0, #2
  90b6f0: 93407c00     	sxtw	x0, w0
  90b6f4: b8606820     	ldr	w0, [x1, x0]
  90b6f8: b9413fe1     	ldr	w1, [sp, #0x13c]
  90b6fc: 6b00003f     	cmp	w1, w0
  90b700: 54fff423     	b.lo	0x90b584 <scrpluto_getFunction(int)+0x44>
  90b704: b9401fe0     	ldr	w0, [sp, #0x1c]
  90b708: 94005191     	bl	0x91fd4c <Scr_AddUndefined(int)>
  90b70c: a8d47bfd     	ldp	x29, x30, [sp], #0x140
  90b710: d65f03c0     	ret


/tmp/owl-getfunction-guest.elf:	file format elf32-unknown

Disassembly of section .text:

0090873c <scrcustom_canonicalPath(char*, int, char const*)>:
  90873c: a9bd7bfd     	stp	x29, x30, [sp, #-0x30]!
  908740: 910003fd     	mov	x29, sp
  908744: b9001fe0     	str	w0, [sp, #0x1c]
  908748: b9001be1     	str	w1, [sp, #0x18]
  90874c: b90017e2     	str	w2, [sp, #0x14]
  908750: b9401fe0     	ldr	w0, [sp, #0x1c]
  908754: 3900001f     	strb	wzr, [x0]
  908758: b94017e2     	ldr	w2, [sp, #0x14]
  90875c: b9401be1     	ldr	w1, [sp, #0x18]
  908760: b9401fe0     	ldr	w0, [sp, #0x1c]
  908764: 97ffffce     	bl	0x90869c <scrcustom_cat(char*, int, char const*)>
  908768: b9002fff     	str	wzr, [sp, #0x2c]
  90876c: 1400001a     	b	0x9087d4 <scrcustom_canonicalPath(char*, int, char const*)+0x98>
  908770: b9402fe0     	ldr	w0, [sp, #0x2c]
  908774: b9401fe1     	ldr	w1, [sp, #0x1c]
  908778: 0b000020     	add	w0, w1, w0
  90877c: 2a0003e0     	mov	w0, w0
  908780: 39c00000     	ldrsb	w0, [x0]
  908784: 7101701f     	cmp	w0, #0x5c
  908788: 54000120     	b.eq	0x9087ac <scrcustom_canonicalPath(char*, int, char const*)+0x70>
  90878c: b9402fe0     	ldr	w0, [sp, #0x2c]
  908790: b9401fe1     	ldr	w1, [sp, #0x1c]
  908794: 0b000020     	add	w0, w1, w0
  908798: 2a0003e0     	mov	w0, w0
  90879c: 39c00000     	ldrsb	w0, [x0]
  9087a0: 97ffff54     	bl	0x9084f0 <scrcustom_lower(char)>
  9087a4: 13001c02     	sxtb	w2, w0
  9087a8: 14000002     	b	0x9087b0 <scrcustom_canonicalPath(char*, int, char const*)+0x74>
  9087ac: 528005e2     	mov	w2, #0x2f               // =47
  9087b0: b9402fe0     	ldr	w0, [sp, #0x2c]
  9087b4: b9401fe1     	ldr	w1, [sp, #0x1c]
  9087b8: 0b000020     	add	w0, w1, w0
  9087bc: 2a0003e0     	mov	w0, w0
  9087c0: 2a0203e1     	mov	w1, w2
  9087c4: 39000001     	strb	w1, [x0]
  9087c8: b9402fe0     	ldr	w0, [sp, #0x2c]
  9087cc: 11000400     	add	w0, w0, #0x1
  9087d0: b9002fe0     	str	w0, [sp, #0x2c]
  9087d4: b9402fe0     	ldr	w0, [sp, #0x2c]
  9087d8: b9401fe1     	ldr	w1, [sp, #0x1c]
  9087dc: 0b000020     	add	w0, w1, w0
  9087e0: 2a0003e0     	mov	w0, w0
  9087e4: 39c00000     	ldrsb	w0, [x0]
  9087e8: 7100001f     	cmp	w0, #0x0
  9087ec: 54fffc21     	b.ne	0x908770 <scrcustom_canonicalPath(char*, int, char const*)+0x34>
  9087f0: b9401fe0     	ldr	w0, [sp, #0x1c]
  9087f4: 97ffff99     	bl	0x908658 <scrcustom_len(char const*)>
  9087f8: b9002be0     	str	w0, [sp, #0x28]
  9087fc: b9402be0     	ldr	w0, [sp, #0x28]
  908800: 7100101f     	cmp	w0, #0x4
  908804: 540003ad     	b.le	0x908878 <scrcustom_canonicalPath(char*, int, char const*)+0x13c>
  908808: b9402be0     	ldr	w0, [sp, #0x28]
  90880c: 51001000     	sub	w0, w0, #0x4
  908810: b9401fe1     	ldr	w1, [sp, #0x1c]
  908814: 0b000020     	add	w0, w1, w0
  908818: 2a0003e2     	mov	w2, w0
  90881c: d0004680     	adrp	x0, 0x11da000 <NAN+0x258>
  908820: 1118c001     	add	w1, w0, #0x630
  908824: 2a0203e0     	mov	w0, w2
  908828: 97ffff6f     	bl	0x9085e4 <scrcustom_equals(char const*, char const*)>
  90882c: 12001c00     	and	w0, w0, #0xff
  908830: 12000000     	and	w0, w0, #0x1
  908834: 7100001f     	cmp	w0, #0x0
  908838: 540001c1     	b.ne	0x908870 <scrcustom_canonicalPath(char*, int, char const*)+0x134>
  90883c: b9402be0     	ldr	w0, [sp, #0x28]
  908840: 51001000     	sub	w0, w0, #0x4
  908844: b9401fe1     	ldr	w1, [sp, #0x1c]
  908848: 0b000020     	add	w0, w1, w0
  90884c: 2a0003e2     	mov	w2, w0
  908850: d0004680     	adrp	x0, 0x11da000 <NAN+0x258>
  908854: 1118a001     	add	w1, w0, #0x628
  908858: 2a0203e0     	mov	w0, w2
  90885c: 97ffff62     	bl	0x9085e4 <scrcustom_equals(char const*, char const*)>
  908860: 12001c00     	and	w0, w0, #0xff
  908864: 12000000     	and	w0, w0, #0x1
  908868: 7100001f     	cmp	w0, #0x0
  90886c: 54000060     	b.eq	0x908878 <scrcustom_canonicalPath(char*, int, char const*)+0x13c>
  908870: 52800020     	mov	w0, #0x1                // =1
  908874: 14000002     	b	0x90887c <scrcustom_canonicalPath(char*, int, char const*)+0x140>
  908878: 52800000     	mov	w0, #0x0                // =0
  90887c: 12000000     	and	w0, w0, #0x1
  908880: 7100001f     	cmp	w0, #0x0
  908884: 540000e0     	b.eq	0x9088a0 <scrcustom_canonicalPath(char*, int, char const*)+0x164>
  908888: b9402be0     	ldr	w0, [sp, #0x28]
  90888c: 51001000     	sub	w0, w0, #0x4
  908890: b9401fe1     	ldr	w1, [sp, #0x1c]
  908894: 0b000020     	add	w0, w1, w0
  908898: 2a0003e0     	mov	w0, w0
  90889c: 3900001f     	strb	wzr, [x0]
  9088a0: d503201f     	nop
  9088a4: a8c37bfd     	ldp	x29, x30, [sp], #0x30
  9088a8: d65f03c0     	ret
