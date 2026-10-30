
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

00a2aaec <HudElem_Alloc(unsigned int, int)>:
  a2aaec: d10083ff     	sub	sp, sp, #0x20
  a2aaf0: b9000fe0     	str	w0, [sp, #0xc]
  a2aaf4: b9000be1     	str	w1, [sp, #0x8]
  a2aaf8: d00076c0     	adrp	x0, 0x1904000 <_GLOBAL_OFFSET_TABLE_+0x7a98>
  a2aafc: b9484000     	ldr	w0, [x0, #0x840]
  a2ab00: bd40001f     	ldr	s31, [x0]
  a2ab04: bd0017ff     	str	s31, [sp, #0x14]
  a2ab08: b9001bff     	str	wzr, [sp, #0x18]
  a2ab0c: b9001fff     	str	wzr, [sp, #0x1c]
  a2ab10: b9401fe1     	ldr	w1, [sp, #0x1c]
  a2ab14: f00076c0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2ab18: b94e5400     	ldr	w0, [x0, #0xe54]
  a2ab1c: 1101c000     	add	w0, w0, #0x70
  a2ab20: 0b000020     	add	w0, w1, w0
  a2ab24: 2a0003e0     	mov	w0, w0
  a2ab28: 39400000     	ldrb	w0, [x0]
  a2ab2c: 7100001f     	cmp	w0, #0x0
  a2ab30: 540039c1     	b.ne	0xa2b268 <HudElem_Alloc(unsigned int, int)+0x77c>
  a2ab34: f00076c2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2ab38: b94e5442     	ldr	w2, [x2, #0xe54]
  a2ab3c: b9401be1     	ldr	w1, [sp, #0x18]
  a2ab40: 2a0103e0     	mov	w0, w1
  a2ab44: 531c6c00     	lsl	w0, w0, #4
  a2ab48: 0b010000     	add	w0, w0, w1
  a2ab4c: 531d7000     	lsl	w0, w0, #3
  a2ab50: 11010000     	add	w0, w0, #0x40
  a2ab54: 93407c00     	sxtw	x0, w0
  a2ab58: 8b000040     	add	x0, x2, x0
  a2ab5c: b900041f     	str	wzr, [x0, #0x4]
  a2ab60: f00076c2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2ab64: b94e5442     	ldr	w2, [x2, #0xe54]
  a2ab68: b9401be1     	ldr	w1, [sp, #0x18]
  a2ab6c: 2a0103e0     	mov	w0, w1
  a2ab70: 531c6c00     	lsl	w0, w0, #4
  a2ab74: 0b010000     	add	w0, w0, w1
  a2ab78: 531d7000     	lsl	w0, w0, #3
  a2ab7c: 11004000     	add	w0, w0, #0x10
  a2ab80: 93407c00     	sxtw	x0, w0
  a2ab84: 8b000040     	add	x0, x2, x0
  a2ab88: b9000c1f     	str	wzr, [x0, #0xc]
  a2ab8c: f00076c2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2ab90: b94e5442     	ldr	w2, [x2, #0xe54]
  a2ab94: b9401be1     	ldr	w1, [sp, #0x18]
  a2ab98: 2a0103e0     	mov	w0, w1
  a2ab9c: 531c6c00     	lsl	w0, w0, #4
  a2aba0: 0b010000     	add	w0, w0, w1
  a2aba4: 531d7000     	lsl	w0, w0, #3
  a2aba8: 11008000     	add	w0, w0, #0x20
  a2abac: 93407c00     	sxtw	x0, w0
  a2abb0: b820685f     	str	wzr, [x2, x0]
  a2abb4: f00076c2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2abb8: b94e5442     	ldr	w2, [x2, #0xe54]
  a2abbc: b9401be1     	ldr	w1, [sp, #0x18]
  a2abc0: 2a0103e0     	mov	w0, w1
  a2abc4: 531c6c00     	lsl	w0, w0, #4
  a2abc8: 0b010000     	add	w0, w0, w1
  a2abcc: 531d7000     	lsl	w0, w0, #3
  a2abd0: 11010000     	add	w0, w0, #0x40
  a2abd4: 93407c00     	sxtw	x0, w0
  a2abd8: 8b000040     	add	x0, x2, x0
  a2abdc: b9000c1f     	str	wzr, [x0, #0xc]
  a2abe0: f00076c2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2abe4: b94e5442     	ldr	w2, [x2, #0xe54]
  a2abe8: b9401be1     	ldr	w1, [sp, #0x18]
  a2abec: 2a0103e0     	mov	w0, w1
  a2abf0: 531c6c00     	lsl	w0, w0, #4
  a2abf4: 0b010000     	add	w0, w0, w1
  a2abf8: 531d7000     	lsl	w0, w0, #3
  a2abfc: 11010000     	add	w0, w0, #0x40
  a2ac00: 93407c00     	sxtw	x0, w0
  a2ac04: 8b000040     	add	x0, x2, x0
  a2ac08: b900081f     	str	wzr, [x0, #0x8]
  a2ac0c: f00076c2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2ac10: b94e5442     	ldr	w2, [x2, #0xe54]
  a2ac14: b9401be1     	ldr	w1, [sp, #0x18]
  a2ac18: 2a0103e0     	mov	w0, w1
  a2ac1c: 531c6c00     	lsl	w0, w0, #4
  a2ac20: 0b010000     	add	w0, w0, w1
  a2ac24: 531d7000     	lsl	w0, w0, #3
  a2ac28: 1100c000     	add	w0, w0, #0x30
  a2ac2c: 93407c00     	sxtw	x0, w0
  a2ac30: b820685f     	str	wzr, [x2, x0]
  a2ac34: f00076c2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2ac38: b94e5442     	ldr	w2, [x2, #0xe54]
  a2ac3c: b9401be1     	ldr	w1, [sp, #0x18]
  a2ac40: 2a0103e0     	mov	w0, w1
  a2ac44: 531c6c00     	lsl	w0, w0, #4
  a2ac48: 0b010000     	add	w0, w0, w1
  a2ac4c: 531d7000     	lsl	w0, w0, #3
  a2ac50: 11004000     	add	w0, w0, #0x10
  a2ac54: 93407c00     	sxtw	x0, w0
  a2ac58: 8b000040     	add	x0, x2, x0
  a2ac5c: b900041f     	str	wzr, [x0, #0x4]
  a2ac60: f00076c2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2ac64: b94e5442     	ldr	w2, [x2, #0xe54]
  a2ac68: b9401be1     	ldr	w1, [sp, #0x18]
  a2ac6c: 2a0103e0     	mov	w0, w1
  a2ac70: 531c6c00     	lsl	w0, w0, #4
  a2ac74: 0b010000     	add	w0, w0, w1
  a2ac78: 531d7000     	lsl	w0, w0, #3
  a2ac7c: 1101c000     	add	w0, w0, #0x70
  a2ac80: 93407c00     	sxtw	x0, w0
  a2ac84: 8b000040     	add	x0, x2, x0
  a2ac88: 3900101f     	strb	wzr, [x0, #0x4]
  a2ac8c: f00076c2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2ac90: b94e5442     	ldr	w2, [x2, #0xe54]
  a2ac94: b9401be1     	ldr	w1, [sp, #0x18]
  a2ac98: 2a0103e0     	mov	w0, w1
  a2ac9c: 531c6c00     	lsl	w0, w0, #4
  a2aca0: 0b010000     	add	w0, w0, w1
  a2aca4: 531d7000     	lsl	w0, w0, #3
  a2aca8: 11008000     	add	w0, w0, #0x20
  a2acac: 93407c00     	sxtw	x0, w0
  a2acb0: 8b000040     	add	x0, x2, x0
  a2acb4: b900041f     	str	wzr, [x0, #0x4]
  a2acb8: f00076c2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2acbc: b94e5442     	ldr	w2, [x2, #0xe54]
  a2acc0: b9401be1     	ldr	w1, [sp, #0x18]
  a2acc4: 2a0103e0     	mov	w0, w1
  a2acc8: 531c6c00     	lsl	w0, w0, #4
  a2accc: 0b010000     	add	w0, w0, w1
  a2acd0: 531d7000     	lsl	w0, w0, #3
  a2acd4: 1100c000     	add	w0, w0, #0x30
  a2acd8: 93407c00     	sxtw	x0, w0
  a2acdc: 8b000040     	add	x0, x2, x0
  a2ace0: b900041f     	str	wzr, [x0, #0x4]
  a2ace4: f00076c2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2ace8: b94e5442     	ldr	w2, [x2, #0xe54]
  a2acec: b9401be1     	ldr	w1, [sp, #0x18]
  a2acf0: 2a0103e0     	mov	w0, w1
  a2acf4: 531c6c00     	lsl	w0, w0, #4
  a2acf8: 0b010000     	add	w0, w0, w1
  a2acfc: 531d7000     	lsl	w0, w0, #3
  a2ad00: 1100c000     	add	w0, w0, #0x30
  a2ad04: 93407c00     	sxtw	x0, w0
  a2ad08: 8b000040     	add	x0, x2, x0
  a2ad0c: b900081f     	str	wzr, [x0, #0x8]
  a2ad10: f00076c2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2ad14: b94e5442     	ldr	w2, [x2, #0xe54]
  a2ad18: b9401be1     	ldr	w1, [sp, #0x18]
  a2ad1c: 2a0103e0     	mov	w0, w1
  a2ad20: 531c6c00     	lsl	w0, w0, #4
  a2ad24: 0b010000     	add	w0, w0, w1
  a2ad28: 531d7000     	lsl	w0, w0, #3
  a2ad2c: 11014000     	add	w0, w0, #0x50
  a2ad30: 93407c00     	sxtw	x0, w0
  a2ad34: 52807fe1     	mov	w1, #0x3ff              // =1023
  a2ad38: 78206841     	strh	w1, [x2, x0]
  a2ad3c: f00076c2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2ad40: b94e5442     	ldr	w2, [x2, #0xe54]
  a2ad44: b9401be1     	ldr	w1, [sp, #0x18]
  a2ad48: 2a0103e0     	mov	w0, w1
  a2ad4c: 531c6c00     	lsl	w0, w0, #4
  a2ad50: 0b010000     	add	w0, w0, w1
  a2ad54: 531d7000     	lsl	w0, w0, #3
  a2ad58: 11018000     	add	w0, w0, #0x60
  a2ad5c: 93407c00     	sxtw	x0, w0
  a2ad60: 8b000040     	add	x0, x2, x0
  a2ad64: 7900081f     	strh	wzr, [x0, #0x4]
  a2ad68: f00076c2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2ad6c: b94e5442     	ldr	w2, [x2, #0xe54]
  a2ad70: b9401be1     	ldr	w1, [sp, #0x18]
  a2ad74: 2a0103e0     	mov	w0, w1
  a2ad78: 531c6c00     	lsl	w0, w0, #4
  a2ad7c: 0b010000     	add	w0, w0, w1
  a2ad80: 531d7000     	lsl	w0, w0, #3
  a2ad84: 11014000     	add	w0, w0, #0x50
  a2ad88: 93407c00     	sxtw	x0, w0
  a2ad8c: 8b000040     	add	x0, x2, x0
  a2ad90: 7900081f     	strh	wzr, [x0, #0x4]
  a2ad94: f00076c2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2ad98: b94e5442     	ldr	w2, [x2, #0xe54]
  a2ad9c: b9401be1     	ldr	w1, [sp, #0x18]
  a2ada0: 2a0103e0     	mov	w0, w1
  a2ada4: 531c6c00     	lsl	w0, w0, #4
  a2ada8: 0b010000     	add	w0, w0, w1
  a2adac: 531d7000     	lsl	w0, w0, #3
  a2adb0: 11014000     	add	w0, w0, #0x50
  a2adb4: 93407c00     	sxtw	x0, w0
  a2adb8: 8b000040     	add	x0, x2, x0
  a2adbc: 79000c1f     	strh	wzr, [x0, #0x6]
  a2adc0: f00076c2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2adc4: b94e5442     	ldr	w2, [x2, #0xe54]
  a2adc8: b9401be1     	ldr	w1, [sp, #0x18]
  a2adcc: 2a0103e0     	mov	w0, w1
  a2add0: 531c6c00     	lsl	w0, w0, #4
  a2add4: 0b010000     	add	w0, w0, w1
  a2add8: 531d7000     	lsl	w0, w0, #3
  a2addc: 11018000     	add	w0, w0, #0x60
  a2ade0: 93407c00     	sxtw	x0, w0
  a2ade4: 8b000040     	add	x0, x2, x0
  a2ade8: 79000c1f     	strh	wzr, [x0, #0x6]
  a2adec: f00076c2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2adf0: b94e5442     	ldr	w2, [x2, #0xe54]
  a2adf4: b9401be1     	ldr	w1, [sp, #0x18]
  a2adf8: 2a0103e0     	mov	w0, w1
  a2adfc: 531c6c00     	lsl	w0, w0, #4
  a2ae00: 0b010000     	add	w0, w0, w1
  a2ae04: 531d7000     	lsl	w0, w0, #3
  a2ae08: 11018000     	add	w0, w0, #0x60
  a2ae0c: 93407c00     	sxtw	x0, w0
  a2ae10: 8b000040     	add	x0, x2, x0
  a2ae14: 7900101f     	strh	wzr, [x0, #0x8]
  a2ae18: f00076c2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2ae1c: b94e5442     	ldr	w2, [x2, #0xe54]
  a2ae20: b9401be1     	ldr	w1, [sp, #0x18]
  a2ae24: 2a0103e0     	mov	w0, w1
  a2ae28: 531c6c00     	lsl	w0, w0, #4
  a2ae2c: 0b010000     	add	w0, w0, w1
  a2ae30: 531d7000     	lsl	w0, w0, #3
  a2ae34: 11018000     	add	w0, w0, #0x60
  a2ae38: 93407c00     	sxtw	x0, w0
  a2ae3c: 8b000040     	add	x0, x2, x0
  a2ae40: 7900141f     	strh	wzr, [x0, #0xa]
  a2ae44: f00076c2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2ae48: b94e5442     	ldr	w2, [x2, #0xe54]
  a2ae4c: b9401be1     	ldr	w1, [sp, #0x18]
  a2ae50: 2a0103e0     	mov	w0, w1
  a2ae54: 531c6c00     	lsl	w0, w0, #4
  a2ae58: 0b010000     	add	w0, w0, w1
  a2ae5c: 531d7000     	lsl	w0, w0, #3
  a2ae60: 11018000     	add	w0, w0, #0x60
  a2ae64: 93407c00     	sxtw	x0, w0
  a2ae68: 8b000040     	add	x0, x2, x0
  a2ae6c: 7900041f     	strh	wzr, [x0, #0x2]
  a2ae70: f00076c2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2ae74: b94e5442     	ldr	w2, [x2, #0xe54]
  a2ae78: b9401be1     	ldr	w1, [sp, #0x18]
  a2ae7c: 2a0103e0     	mov	w0, w1
  a2ae80: 531c6c00     	lsl	w0, w0, #4
  a2ae84: 0b010000     	add	w0, w0, w1
  a2ae88: 531d7000     	lsl	w0, w0, #3
  a2ae8c: 11014000     	add	w0, w0, #0x50
  a2ae90: 93407c00     	sxtw	x0, w0
  a2ae94: 8b000040     	add	x0, x2, x0
  a2ae98: 7900041f     	strh	wzr, [x0, #0x2]
  a2ae9c: f00076c2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2aea0: b94e5442     	ldr	w2, [x2, #0xe54]
  a2aea4: b9401be1     	ldr	w1, [sp, #0x18]
  a2aea8: 2a0103e0     	mov	w0, w1
  a2aeac: 531c6c00     	lsl	w0, w0, #4
  a2aeb0: 0b010000     	add	w0, w0, w1
  a2aeb4: 531d7000     	lsl	w0, w0, #3
  a2aeb8: 11014000     	add	w0, w0, #0x50
  a2aebc: 93407c00     	sxtw	x0, w0
  a2aec0: 8b000040     	add	x0, x2, x0
  a2aec4: 7900101f     	strh	wzr, [x0, #0x8]
  a2aec8: f00076c2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2aecc: b94e5442     	ldr	w2, [x2, #0xe54]
  a2aed0: b9401be1     	ldr	w1, [sp, #0x18]
  a2aed4: 2a0103e0     	mov	w0, w1
  a2aed8: 531c6c00     	lsl	w0, w0, #4
  a2aedc: 0b010000     	add	w0, w0, w1
  a2aee0: 531d7000     	lsl	w0, w0, #3
  a2aee4: 11014000     	add	w0, w0, #0x50
  a2aee8: 93407c00     	sxtw	x0, w0
  a2aeec: 8b000040     	add	x0, x2, x0
  a2aef0: 7900141f     	strh	wzr, [x0, #0xa]
  a2aef4: f00076c2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2aef8: b94e5442     	ldr	w2, [x2, #0xe54]
  a2aefc: b9401be1     	ldr	w1, [sp, #0x18]
  a2af00: 2a0103e0     	mov	w0, w1
  a2af04: 531c6c00     	lsl	w0, w0, #4
  a2af08: 0b010000     	add	w0, w0, w1
  a2af0c: 531d7000     	lsl	w0, w0, #3
  a2af10: 11014000     	add	w0, w0, #0x50
  a2af14: 93407c00     	sxtw	x0, w0
  a2af18: 8b000040     	add	x0, x2, x0
  a2af1c: 7900181f     	strh	wzr, [x0, #0xc]
  a2af20: f00076c2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2af24: b94e5442     	ldr	w2, [x2, #0xe54]
  a2af28: b9401be1     	ldr	w1, [sp, #0x18]
  a2af2c: 2a0103e0     	mov	w0, w1
  a2af30: 531c6c00     	lsl	w0, w0, #4
  a2af34: 0b010000     	add	w0, w0, w1
  a2af38: 531d7000     	lsl	w0, w0, #3
  a2af3c: 11014000     	add	w0, w0, #0x50
  a2af40: 93407c00     	sxtw	x0, w0
  a2af44: 8b000040     	add	x0, x2, x0
  a2af48: 79001c1f     	strh	wzr, [x0, #0xe]
  a2af4c: f00076c2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2af50: b94e5442     	ldr	w2, [x2, #0xe54]
  a2af54: b9401be1     	ldr	w1, [sp, #0x18]
  a2af58: 2a0103e0     	mov	w0, w1
  a2af5c: 531c6c00     	lsl	w0, w0, #4
  a2af60: 0b010000     	add	w0, w0, w1
  a2af64: 531d7000     	lsl	w0, w0, #3
  a2af68: 11018000     	add	w0, w0, #0x60
  a2af6c: 93407c00     	sxtw	x0, w0
  a2af70: 7820685f     	strh	wzr, [x2, x0]
  a2af74: f00076c2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2af78: b94e5442     	ldr	w2, [x2, #0xe54]
  a2af7c: b9401be1     	ldr	w1, [sp, #0x18]
  a2af80: 2a0103e0     	mov	w0, w1
  a2af84: 531c6c00     	lsl	w0, w0, #4
  a2af88: 0b010000     	add	w0, w0, w1
  a2af8c: 531d7000     	lsl	w0, w0, #3
  a2af90: 93407c00     	sxtw	x0, w0
  a2af94: b820685f     	str	wzr, [x2, x0]
  a2af98: f00076c2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2af9c: b94e5442     	ldr	w2, [x2, #0xe54]
  a2afa0: b9401be1     	ldr	w1, [sp, #0x18]
  a2afa4: 2a0103e0     	mov	w0, w1
  a2afa8: 531c6c00     	lsl	w0, w0, #4
  a2afac: 0b010000     	add	w0, w0, w1
  a2afb0: 531d7000     	lsl	w0, w0, #3
  a2afb4: 93407c00     	sxtw	x0, w0
  a2afb8: 8b000040     	add	x0, x2, x0
  a2afbc: b900041f     	str	wzr, [x0, #0x4]
  a2afc0: f00076c2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2afc4: b94e5442     	ldr	w2, [x2, #0xe54]
  a2afc8: b9401be1     	ldr	w1, [sp, #0x18]
  a2afcc: 2a0103e0     	mov	w0, w1
  a2afd0: 531c6c00     	lsl	w0, w0, #4
  a2afd4: 0b010000     	add	w0, w0, w1
  a2afd8: 531d7000     	lsl	w0, w0, #3
  a2afdc: 93407c00     	sxtw	x0, w0
  a2afe0: 8b000040     	add	x0, x2, x0
  a2afe4: b900081f     	str	wzr, [x0, #0x8]
  a2afe8: b9401be1     	ldr	w1, [sp, #0x18]
  a2afec: 2a0103e0     	mov	w0, w1
  a2aff0: 531c6c00     	lsl	w0, w0, #4
  a2aff4: 0b010000     	add	w0, w0, w1
  a2aff8: 531d7000     	lsl	w0, w0, #3
  a2affc: 2a0003e1     	mov	w1, w0
  a2b000: d00076c0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2b004: b94e5400     	ldr	w0, [x0, #0xe54]
  a2b008: 0b000020     	add	w0, w1, w0
  a2b00c: b90013e0     	str	w0, [sp, #0x10]
  a2b010: b94013e0     	ldr	w0, [sp, #0x10]
  a2b014: 52800021     	mov	w1, #0x1                // =1
  a2b018: 3901c001     	strb	w1, [x0, #0x70]
  a2b01c: b94013e0     	ldr	w0, [sp, #0x10]
  a2b020: 3901c41f     	strb	wzr, [x0, #0x71]
  a2b024: b94013e0     	ldr	w0, [sp, #0x10]
  a2b028: 3901c81f     	strb	wzr, [x0, #0x72]
  a2b02c: b94013e0     	ldr	w0, [sp, #0x10]
  a2b030: 3901cc1f     	strb	wzr, [x0, #0x73]
  a2b034: d00076c2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2b038: b94e5442     	ldr	w2, [x2, #0xe54]
  a2b03c: b9401be1     	ldr	w1, [sp, #0x18]
  a2b040: 2a0103e0     	mov	w0, w1
  a2b044: 531c6c00     	lsl	w0, w0, #4
  a2b048: 0b010000     	add	w0, w0, w1
  a2b04c: 531d7000     	lsl	w0, w0, #3
  a2b050: 11004000     	add	w0, w0, #0x10
  a2b054: 93407c00     	sxtw	x0, w0
  a2b058: 8b000040     	add	x0, x2, x0
  a2b05c: 12800001     	mov	w1, #-0x1               // =-1
  a2b060: b9000801     	str	w1, [x0, #0x8]
  a2b064: d00076c2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2b068: b94e5442     	ldr	w2, [x2, #0xe54]
  a2b06c: b9401be1     	ldr	w1, [sp, #0x18]
  a2b070: 2a0103e0     	mov	w0, w1
  a2b074: 531c6c00     	lsl	w0, w0, #4
  a2b078: 0b010000     	add	w0, w0, w1
  a2b07c: 531d7000     	lsl	w0, w0, #3
  a2b080: 11010000     	add	w0, w0, #0x40
  a2b084: 93407c00     	sxtw	x0, w0
  a2b088: b820685f     	str	wzr, [x2, x0]
  a2b08c: d00076c2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2b090: b94e5442     	ldr	w2, [x2, #0xe54]
  a2b094: b9401be1     	ldr	w1, [sp, #0x18]
  a2b098: 2a0103e0     	mov	w0, w1
  a2b09c: 531c6c00     	lsl	w0, w0, #4
  a2b0a0: 0b010000     	add	w0, w0, w1
  a2b0a4: 531d7000     	lsl	w0, w0, #3
  a2b0a8: 93407c00     	sxtw	x0, w0
  a2b0ac: 8b000040     	add	x0, x2, x0
  a2b0b0: bd4017ff     	ldr	s31, [sp, #0x14]
  a2b0b4: bd000c1f     	str	s31, [x0, #0xc]
  a2b0b8: d00076c2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2b0bc: b94e5442     	ldr	w2, [x2, #0xe54]
  a2b0c0: b9401be1     	ldr	w1, [sp, #0x18]
  a2b0c4: 2a0103e0     	mov	w0, w1
  a2b0c8: 531c6c00     	lsl	w0, w0, #4
  a2b0cc: 0b010000     	add	w0, w0, w1
  a2b0d0: 531d7000     	lsl	w0, w0, #3
  a2b0d4: 11020000     	add	w0, w0, #0x80
  a2b0d8: 93407c00     	sxtw	x0, w0
  a2b0dc: 8b000040     	add	x0, x2, x0
  a2b0e0: 52800021     	mov	w1, #0x1                // =1
  a2b0e4: b9000401     	str	w1, [x0, #0x4]
  a2b0e8: d00076c2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2b0ec: b94e5442     	ldr	w2, [x2, #0xe54]
  a2b0f0: b9401be1     	ldr	w1, [sp, #0x18]
  a2b0f4: 2a0103e0     	mov	w0, w1
  a2b0f8: 531c6c00     	lsl	w0, w0, #4
  a2b0fc: 0b010000     	add	w0, w0, w1
  a2b100: 531d7000     	lsl	w0, w0, #3
  a2b104: 11004000     	add	w0, w0, #0x10
  a2b108: 93407c00     	sxtw	x0, w0
  a2b10c: b820685f     	str	wzr, [x2, x0]
  a2b110: d00076c2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2b114: b94e5442     	ldr	w2, [x2, #0xe54]
  a2b118: b9401be1     	ldr	w1, [sp, #0x18]
  a2b11c: 2a0103e0     	mov	w0, w1
  a2b120: 531c6c00     	lsl	w0, w0, #4
  a2b124: 0b010000     	add	w0, w0, w1
  a2b128: 531d7000     	lsl	w0, w0, #3
  a2b12c: 11008000     	add	w0, w0, #0x20
  a2b130: 93407c00     	sxtw	x0, w0
  a2b134: 8b000040     	add	x0, x2, x0
  a2b138: b900081f     	str	wzr, [x0, #0x8]
  a2b13c: d00076c2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2b140: b94e5442     	ldr	w2, [x2, #0xe54]
  a2b144: b9401be1     	ldr	w1, [sp, #0x18]
  a2b148: 2a0103e0     	mov	w0, w1
  a2b14c: 531c6c00     	lsl	w0, w0, #4
  a2b150: 0b010000     	add	w0, w0, w1
  a2b154: 531d7000     	lsl	w0, w0, #3
  a2b158: 11008000     	add	w0, w0, #0x20
  a2b15c: 93407c00     	sxtw	x0, w0
  a2b160: 8b000040     	add	x0, x2, x0
  a2b164: b9000c1f     	str	wzr, [x0, #0xc]
  a2b168: b9401be1     	ldr	w1, [sp, #0x18]
  a2b16c: 2a0103e0     	mov	w0, w1
  a2b170: 531c6c00     	lsl	w0, w0, #4
  a2b174: 0b010000     	add	w0, w0, w1
  a2b178: 531d7000     	lsl	w0, w0, #3
  a2b17c: 2a0003e1     	mov	w1, w0
  a2b180: d00076c0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2b184: b94e5400     	ldr	w0, [x0, #0xe54]
  a2b188: 0b000020     	add	w0, w1, w0
  a2b18c: b90013e0     	str	w0, [sp, #0x10]
  a2b190: b94013e0     	ldr	w0, [sp, #0x10]
  a2b194: 3901d81f     	strb	wzr, [x0, #0x76]
  a2b198: b94013e0     	ldr	w0, [sp, #0x10]
  a2b19c: 3901dc1f     	strb	wzr, [x0, #0x77]
  a2b1a0: b94013e0     	ldr	w0, [sp, #0x10]
  a2b1a4: 3901e01f     	strb	wzr, [x0, #0x78]
  a2b1a8: b94013e0     	ldr	w0, [sp, #0x10]
  a2b1ac: 12800001     	mov	w1, #-0x1               // =-1
  a2b1b0: 3901e401     	strb	w1, [x0, #0x79]
  a2b1b4: d00076c2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2b1b8: b94e5442     	ldr	w2, [x2, #0xe54]
  a2b1bc: b9401be1     	ldr	w1, [sp, #0x18]
  a2b1c0: 2a0103e0     	mov	w0, w1
  a2b1c4: 531c6c00     	lsl	w0, w0, #4
  a2b1c8: 0b010000     	add	w0, w0, w1
  a2b1cc: 531d7000     	lsl	w0, w0, #3
  a2b1d0: 1100c000     	add	w0, w0, #0x30
  a2b1d4: 93407c00     	sxtw	x0, w0
  a2b1d8: 8b000040     	add	x0, x2, x0
  a2b1dc: b9000c1f     	str	wzr, [x0, #0xc]
  a2b1e0: d00076c2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2b1e4: b94e5442     	ldr	w2, [x2, #0xe54]
  a2b1e8: b9401be1     	ldr	w1, [sp, #0x18]
  a2b1ec: 2a0103e0     	mov	w0, w1
  a2b1f0: 531c6c00     	lsl	w0, w0, #4
  a2b1f4: 0b010000     	add	w0, w0, w1
  a2b1f8: 531d7000     	lsl	w0, w0, #3
  a2b1fc: 1101c000     	add	w0, w0, #0x70
  a2b200: 93407c00     	sxtw	x0, w0
  a2b204: 8b000040     	add	x0, x2, x0
  a2b208: b9400fe1     	ldr	w1, [sp, #0xc]
  a2b20c: b9000c01     	str	w1, [x0, #0xc]
  a2b210: d00076c2     	adrp	x2, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2b214: b94e5442     	ldr	w2, [x2, #0xe54]
  a2b218: b9401be1     	ldr	w1, [sp, #0x18]
  a2b21c: 2a0103e0     	mov	w0, w1
  a2b220: 531c6c00     	lsl	w0, w0, #4
  a2b224: 0b010000     	add	w0, w0, w1
  a2b228: 531d7000     	lsl	w0, w0, #3
  a2b22c: 11020000     	add	w0, w0, #0x80
  a2b230: 93407c00     	sxtw	x0, w0
  a2b234: b9400be1     	ldr	w1, [sp, #0x8]
  a2b238: b8206841     	str	w1, [x2, x0]
  a2b23c: b9401be1     	ldr	w1, [sp, #0x18]
  a2b240: 2a0103e0     	mov	w0, w1
  a2b244: 531c6c00     	lsl	w0, w0, #4
  a2b248: 0b010000     	add	w0, w0, w1
  a2b24c: 531d7000     	lsl	w0, w0, #3
  a2b250: 2a0003e1     	mov	w1, w0
  a2b254: d00076c0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2b258: b94e5400     	ldr	w0, [x0, #0xe54]
  a2b25c: 0b000020     	add	w0, w1, w0
  a2b260: 2a0003e0     	mov	w0, w0
  a2b264: 1400000d     	b	0xa2b298 <HudElem_Alloc(unsigned int, int)+0x7ac>
  a2b268: b9401fe0     	ldr	w0, [sp, #0x1c]
  a2b26c: 11022000     	add	w0, w0, #0x88
  a2b270: b9001fe0     	str	w0, [sp, #0x1c]
  a2b274: b9401be0     	ldr	w0, [sp, #0x18]
  a2b278: 11000400     	add	w0, w0, #0x1
  a2b27c: b9001be0     	str	w0, [sp, #0x18]
  a2b280: b9401fe1     	ldr	w1, [sp, #0x1c]
  a2b284: 528a1be0     	mov	w0, #0x50df             // =20703
  a2b288: 72a00040     	movk	w0, #0x2, lsl #16
  a2b28c: 6b00003f     	cmp	w1, w0
  a2b290: 54ffc409     	b.ls	0xa2ab10 <HudElem_Alloc(unsigned int, int)+0x24>
  a2b294: d2800000     	mov	x0, #0x0                // =0
  a2b298: 910083ff     	add	sp, sp, #0x20
  a2b29c: d65f03c0     	ret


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

00a0f29c <ClientDisconnect(unsigned int)>:
  a0f29c: a9b97bfd     	stp	x29, x30, [sp, #-0x70]!
  a0f2a0: 910003fd     	mov	x29, sp
  a0f2a4: f9000bf3     	str	x19, [sp, #0x10]
  a0f2a8: b9002fe0     	str	w0, [sp, #0x2c]
  a0f2ac: d00077a0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a0f2b0: b94e5800     	ldr	w0, [x0, #0xe58]
  a0f2b4: b9400002     	ldr	w2, [x0]
  a0f2b8: b9402fe1     	ldr	w1, [sp, #0x2c]
  a0f2bc: 528b0100     	mov	w0, #0x5808             // =22536
  a0f2c0: 1b007c20     	mul	w0, w1, w0
  a0f2c4: 2a0203e1     	mov	w1, w2
  a0f2c8: 0b010000     	add	w0, w0, w1
  a0f2cc: b90053e0     	str	w0, [sp, #0x50]
  a0f2d0: b9402fe1     	ldr	w1, [sp, #0x2c]
  a0f2d4: 52806380     	mov	w0, #0x31c              // =796
  a0f2d8: 1b007c21     	mul	w1, w1, w0
  a0f2dc: 900077a0     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  a0f2e0: b947d400     	ldr	w0, [x0, #0x7d4]
  a0f2e4: 0b000020     	add	w0, w1, w0
  a0f2e8: b9004fe0     	str	w0, [sp, #0x4c]
  a0f2ec: f0007760     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  a0f2f0: b9478c00     	ldr	w0, [x0, #0x78c]
  a0f2f4: b9401400     	ldr	w0, [x0, #0x14]
  a0f2f8: 7100001f     	cmp	w0, #0x0
  a0f2fc: 54000300     	b.eq	0xa0f35c <ClientDisconnect(unsigned int)+0xc0>
  a0f300: f0007760     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  a0f304: b9478c00     	ldr	w0, [x0, #0x78c]
  a0f308: b9400800     	ldr	w0, [x0, #0x8]
  a0f30c: f100001f     	cmp	x0, #0x0
  a0f310: 54000261     	b.ne	0xa0f35c <ClientDisconnect(unsigned int)+0xc0>
  a0f314: f0003ec0     	adrp	x0, 0x11ea000 <NAN+0x440>
  a0f318: 110d6001     	add	w1, w0, #0x358
  a0f31c: 52800000     	mov	w0, #0x0                // =0
  a0f320: 97fc4177     	bl	0x91f8fc <Scr_AddString(int, char*)>
  a0f324: f0003ec0     	adrp	x0, 0x11ea000 <NAN+0x440>
  a0f328: 110da001     	add	w1, w0, #0x368
  a0f32c: 52800000     	mov	w0, #0x0                // =0
  a0f330: 97fc4173     	bl	0x91f8fc <Scr_AddString(int, char*)>
  a0f334: b9404fe0     	ldr	w0, [sp, #0x4c]
  a0f338: b9400004     	ldr	w4, [x0]
  a0f33c: d00077a0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a0f340: b9461400     	ldr	w0, [x0, #0x614]
  a0f344: 79466400     	ldrh	w0, [x0, #0x332]
  a0f348: 52800043     	mov	w3, #0x2                // =2
  a0f34c: 2a0003e2     	mov	w2, w0
  a0f350: 52800001     	mov	w1, #0x0                // =0
  a0f354: 2a0403e0     	mov	w0, w4
  a0f358: 97fc51ca     	bl	0x923a80 <Scr_NotifyNum(int, unsigned int, unsigned int, unsigned int)>
  a0f35c: b90063ff     	str	wzr, [sp, #0x60]
  a0f360: d00077a0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a0f364: b94e5800     	ldr	w0, [x0, #0xe58]
  a0f368: b9404800     	ldr	w0, [x0, #0x48]
  a0f36c: 7100001f     	cmp	w0, #0x0
  a0f370: 54000b8d     	b.le	0xa0f4e0 <ClientDisconnect(unsigned int)+0x244>
  a0f374: b9005bff     	str	wzr, [sp, #0x58]
  a0f378: 900077a0     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  a0f37c: b947d400     	ldr	w0, [x0, #0x7d4]
  a0f380: b9005fe0     	str	w0, [sp, #0x5c]
  a0f384: d00077a0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a0f388: b94e5800     	ldr	w0, [x0, #0xe58]
  a0f38c: b9400000     	ldr	w0, [x0]
  a0f390: b9006fe0     	str	w0, [sp, #0x6c]
  a0f394: b9406fe1     	ldr	w1, [sp, #0x6c]
  a0f398: 528a8600     	mov	w0, #0x5430             // =21552
  a0f39c: 0b000020     	add	w0, w1, w0
  a0f3a0: 2a0003e0     	mov	w0, w0
  a0f3a4: 2a0003e1     	mov	w1, w0
  a0f3a8: b9405be0     	ldr	w0, [sp, #0x58]
  a0f3ac: 0b000020     	add	w0, w1, w0
  a0f3b0: 51002000     	sub	w0, w0, #0x8
  a0f3b4: 2a0003e0     	mov	w0, w0
  a0f3b8: b9400000     	ldr	w0, [x0]
  a0f3bc: 7100001f     	cmp	w0, #0x0
  a0f3c0: 54000700     	b.eq	0xa0f4a0 <ClientDisconnect(unsigned int)+0x204>
  a0f3c4: b9406fe1     	ldr	w1, [sp, #0x6c]
  a0f3c8: 528a8600     	mov	w0, #0x5430             // =21552
  a0f3cc: 0b000020     	add	w0, w1, w0
  a0f3d0: 2a0003e0     	mov	w0, w0
  a0f3d4: 2a0003e1     	mov	w1, w0
  a0f3d8: b9405be0     	ldr	w0, [sp, #0x58]
  a0f3dc: 0b000020     	add	w0, w1, w0
  a0f3e0: 51008000     	sub	w0, w0, #0x20
  a0f3e4: 2a0003e0     	mov	w0, w0
  a0f3e8: b9400000     	ldr	w0, [x0]
  a0f3ec: 7100081f     	cmp	w0, #0x2
  a0f3f0: 54000581     	b.ne	0xa0f4a0 <ClientDisconnect(unsigned int)+0x204>
  a0f3f4: b9406fe1     	ldr	w1, [sp, #0x6c]
  a0f3f8: 528ad380     	mov	w0, #0x569c             // =22172
  a0f3fc: 0b000020     	add	w0, w1, w0
  a0f400: 2a0003e0     	mov	w0, w0
  a0f404: 2a0003e1     	mov	w1, w0
  a0f408: b9405be0     	ldr	w0, [sp, #0x58]
  a0f40c: 0b000020     	add	w0, w1, w0
  a0f410: 51003000     	sub	w0, w0, #0xc
  a0f414: 2a0003e0     	mov	w0, w0
  a0f418: b9400000     	ldr	w0, [x0]
  a0f41c: b9402fe1     	ldr	w1, [sp, #0x2c]
  a0f420: 6b00003f     	cmp	w1, w0
  a0f424: 540003e1     	b.ne	0xa0f4a0 <ClientDisconnect(unsigned int)+0x204>
  a0f428: b9406fe1     	ldr	w1, [sp, #0x6c]
  a0f42c: 528a8600     	mov	w0, #0x5430             // =21552
  a0f430: 0b000020     	add	w0, w1, w0
  a0f434: 2a0003e0     	mov	w0, w0
  a0f438: 2a0003e1     	mov	w1, w0
  a0f43c: b9405be0     	ldr	w0, [sp, #0x58]
  a0f440: 0b000020     	add	w0, w1, w0
  a0f444: 51004000     	sub	w0, w0, #0x10
  a0f448: 2a0003e0     	mov	w0, w0
  a0f44c: b9400000     	ldr	w0, [x0]
  a0f450: 7100001f     	cmp	w0, #0x0
  a0f454: 5400026c     	b.gt	0xa0f4a0 <ClientDisconnect(unsigned int)+0x204>
  a0f458: b9405fe0     	ldr	w0, [sp, #0x5c]
  a0f45c: 9400462a     	bl	0xa20d04 <StopFollowing(gentity_t*)>
  a0f460: d00077a0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a0f464: b94e5800     	ldr	w0, [x0, #0xe58]
  a0f468: b9400001     	ldr	w1, [x0]
  a0f46c: 528a8600     	mov	w0, #0x5430             // =21552
  a0f470: 0b000020     	add	w0, w1, w0
  a0f474: 2a0003e0     	mov	w0, w0
  a0f478: 2a0003e1     	mov	w1, w0
  a0f47c: b9405be0     	ldr	w0, [sp, #0x58]
  a0f480: 0b000020     	add	w0, w1, w0
  a0f484: 51004000     	sub	w0, w0, #0x10
  a0f488: 2a0003e0     	mov	w0, w0
  a0f48c: b900001f     	str	wzr, [x0]
  a0f490: d00077a0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a0f494: b94e5800     	ldr	w0, [x0, #0xe58]
  a0f498: b9400000     	ldr	w0, [x0]
  a0f49c: b9006fe0     	str	w0, [sp, #0x6c]
  a0f4a0: b94063e0     	ldr	w0, [sp, #0x60]
  a0f4a4: 11000400     	add	w0, w0, #0x1
  a0f4a8: b90063e0     	str	w0, [sp, #0x60]
  a0f4ac: b9405fe0     	ldr	w0, [sp, #0x5c]
  a0f4b0: 110c7000     	add	w0, w0, #0x31c
  a0f4b4: b9005fe0     	str	w0, [sp, #0x5c]
  a0f4b8: b9405be1     	ldr	w1, [sp, #0x58]
  a0f4bc: 528b0100     	mov	w0, #0x5808             // =22536
  a0f4c0: 0b000020     	add	w0, w1, w0
  a0f4c4: b9005be0     	str	w0, [sp, #0x58]
  a0f4c8: d00077a0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a0f4cc: b94e5800     	ldr	w0, [x0, #0xe58]
  a0f4d0: b9404800     	ldr	w0, [x0, #0x48]
  a0f4d4: b94063e1     	ldr	w1, [sp, #0x60]
  a0f4d8: 6b00003f     	cmp	w1, w0
  a0f4dc: 54fff5cb     	b.lt	0xa0f394 <ClientDisconnect(unsigned int)+0xf8>
  a0f4e0: b94053e0     	ldr	w0, [sp, #0x50]
  a0f4e4: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  a0f4e8: b9541000     	ldr	w0, [x0, #0x1410]
  a0f4ec: 7100081f     	cmp	w0, #0x2
  a0f4f0: 54000061     	b.ne	0xa0f4fc <ClientDisconnect(unsigned int)+0x260>
  a0f4f4: b9404fe0     	ldr	w0, [sp, #0x4c]
  a0f4f8: 94004603     	bl	0xa20d04 <StopFollowing(gentity_t*)>
  a0f4fc: b94053e0     	ldr	w0, [sp, #0x50]
  a0f500: b940fc00     	ldr	w0, [x0, #0xfc]
  a0f504: 12120000     	and	w0, w0, #0x4000
  a0f508: 7100001f     	cmp	w0, #0x0
  a0f50c: 540000c0     	b.eq	0xa0f524 <ClientDisconnect(unsigned int)+0x288>
  a0f510: f0003ec0     	adrp	x0, 0x11ea000 <NAN+0x440>
  a0f514: 110dc002     	add	w2, w0, #0x370
  a0f518: 52800041     	mov	w1, #0x2                // =2
  a0f51c: b9404fe0     	ldr	w0, [sp, #0x4c]
  a0f520: 940253b5     	bl	0xaa43f4 <VEH_UnlinkPlayer(gentity_t*, int, char*)>
  a0f524: b9404fe0     	ldr	w0, [sp, #0x4c]
  a0f528: 94006f5e     	bl	0xa2b2a0 <HudElem_ClientDisconnect(gentity_t*)>
  a0f52c: f0007760     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  a0f530: b9478c00     	ldr	w0, [x0, #0x78c]
  a0f534: b9401400     	ldr	w0, [x0, #0x14]
  a0f538: 7100001f     	cmp	w0, #0x0
  a0f53c: 540002e0     	b.eq	0xa0f598 <ClientDisconnect(unsigned int)+0x2fc>
  a0f540: f0007760     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  a0f544: b9478c00     	ldr	w0, [x0, #0x78c]
  a0f548: b9400800     	ldr	w0, [x0, #0x8]
  a0f54c: f100001f     	cmp	x0, #0x0
  a0f550: 54000241     	b.ne	0xa0f598 <ClientDisconnect(unsigned int)+0x2fc>
  a0f554: b9404fe0     	ldr	w0, [sp, #0x4c]
  a0f558: b9400001     	ldr	w1, [x0]
  a0f55c: d0007760     	adrp	x0, 0x18fd000 <_GLOBAL_OFFSET_TABLE_+0xa98>
  a0f560: b9483000     	ldr	w0, [x0, #0x830]
  a0f564: b9402402     	ldr	w2, [x0, #0x24]
  a0f568: 900077a0     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  a0f56c: b94b8800     	ldr	w0, [x0, #0xb88]
  a0f570: b9400000     	ldr	w0, [x0]
  a0f574: 2a0003e4     	mov	w4, w0
  a0f578: 52800003     	mov	w3, #0x0                // =0
  a0f57c: 52800000     	mov	w0, #0x0                // =0
  a0f580: 97fc456f     	bl	0x920b3c <Scr_ExecEntThreadNum(int, int, int, unsigned int, unsigned int)>
  a0f584: 790097e0     	strh	w0, [sp, #0x4a]
  a0f588: 794097e0     	ldrh	w0, [sp, #0x4a]
  a0f58c: 2a0003e1     	mov	w1, w0
  a0f590: 52800000     	mov	w0, #0x0                // =0
  a0f594: 97de61a0     	bl	0x1a7c14 <void RemoveRefToObject<scriptInstance_t__enumerators, unsigned int>(scriptInstance_t__enumerators, unsigned int)>
  a0f598: 900077a0     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  a0f59c: b947d400     	ldr	w0, [x0, #0x7d4]
  a0f5a0: 110ea000     	add	w0, w0, #0x3a8
  a0f5a4: b9006be0     	str	w0, [sp, #0x68]
  a0f5a8: b9406be0     	ldr	w0, [sp, #0x68]
  a0f5ac: 510c7000     	sub	w0, w0, #0x31c
  a0f5b0: 2a0003e0     	mov	w0, w0
  a0f5b4: b9400000     	ldr	w0, [x0]
  a0f5b8: 530f7c00     	lsr	w0, w0, #15
  a0f5bc: 12001000     	and	w0, w0, #0x1f
  a0f5c0: 51000400     	sub	w0, w0, #0x1
  a0f5c4: b9404fe1     	ldr	w1, [sp, #0x4c]
  a0f5c8: b9400021     	ldr	w1, [x1]
  a0f5cc: 6b01001f     	cmp	w0, w1
  a0f5d0: 540001c1     	b.ne	0xa0f608 <ClientDisconnect(unsigned int)+0x36c>
  a0f5d4: b9406be0     	ldr	w0, [sp, #0x68]
  a0f5d8: 510c7000     	sub	w0, w0, #0x31c
  a0f5dc: 2a0003e0     	mov	w0, w0
  a0f5e0: b9400000     	ldr	w0, [x0]
  a0f5e4: 120c6800     	and	w0, w0, #0xfff07fff
  a0f5e8: 32110000     	orr	w0, w0, #0x8000
  a0f5ec: b9003fe0     	str	w0, [sp, #0x3c]
  a0f5f0: b9406be0     	ldr	w0, [sp, #0x68]
  a0f5f4: 510c7000     	sub	w0, w0, #0x31c
  a0f5f8: 2a0003f3     	mov	w19, w0
  a0f5fc: 9100f3e0     	add	x0, sp, #0x3c
  a0f600: 97e5aef4     	bl	0x37b1d0 <renderOptions_s ghidra_bitcast<renderOptions_s, unsigned int>(unsigned int const&)>
  a0f604: b9000260     	str	w0, [x19]
  a0f608: b9406be0     	ldr	w0, [sp, #0x68]
  a0f60c: b9400000     	ldr	w0, [x0]
  a0f610: 530f7c00     	lsr	w0, w0, #15
  a0f614: 12001000     	and	w0, w0, #0x1f
  a0f618: 51000400     	sub	w0, w0, #0x1
  a0f61c: b9404fe1     	ldr	w1, [sp, #0x4c]
  a0f620: b9400021     	ldr	w1, [x1]
  a0f624: 6b01001f     	cmp	w0, w1
  a0f628: 540000e1     	b.ne	0xa0f644 <ClientDisconnect(unsigned int)+0x3a8>
  a0f62c: b9406be0     	ldr	w0, [sp, #0x68]
  a0f630: b9400000     	ldr	w0, [x0]
  a0f634: 120c6800     	and	w0, w0, #0xfff07fff
  a0f638: 32110001     	orr	w1, w0, #0x8000
  a0f63c: b9406be0     	ldr	w0, [sp, #0x68]
  a0f640: b9000001     	str	w1, [x0]
  a0f644: b9406be0     	ldr	w0, [sp, #0x68]
  a0f648: 110c7000     	add	w0, w0, #0x31c
  a0f64c: 2a0003e0     	mov	w0, w0
  a0f650: b9400000     	ldr	w0, [x0]
  a0f654: 530f7c00     	lsr	w0, w0, #15
  a0f658: 12001000     	and	w0, w0, #0x1f
  a0f65c: 51000400     	sub	w0, w0, #0x1
  a0f660: b9404fe1     	ldr	w1, [sp, #0x4c]
  a0f664: b9400021     	ldr	w1, [x1]
  a0f668: 6b01001f     	cmp	w0, w1
  a0f66c: 540001c1     	b.ne	0xa0f6a4 <ClientDisconnect(unsigned int)+0x408>
  a0f670: b9406be0     	ldr	w0, [sp, #0x68]
  a0f674: 110c7000     	add	w0, w0, #0x31c
  a0f678: 2a0003e0     	mov	w0, w0
  a0f67c: b9400000     	ldr	w0, [x0]
  a0f680: 120c6800     	and	w0, w0, #0xfff07fff
  a0f684: 32110000     	orr	w0, w0, #0x8000
  a0f688: b90043e0     	str	w0, [sp, #0x40]
  a0f68c: b9406be0     	ldr	w0, [sp, #0x68]
  a0f690: 110c7000     	add	w0, w0, #0x31c
  a0f694: 2a0003f3     	mov	w19, w0
  a0f698: 910103e0     	add	x0, sp, #0x40
  a0f69c: 97e5aecd     	bl	0x37b1d0 <renderOptions_s ghidra_bitcast<renderOptions_s, unsigned int>(unsigned int const&)>
  a0f6a0: b9000260     	str	w0, [x19]
  a0f6a4: b9406be0     	ldr	w0, [sp, #0x68]
  a0f6a8: 1118e000     	add	w0, w0, #0x638
  a0f6ac: 2a0003e0     	mov	w0, w0
  a0f6b0: b9400000     	ldr	w0, [x0]
  a0f6b4: 530f7c00     	lsr	w0, w0, #15
  a0f6b8: 12001000     	and	w0, w0, #0x1f
  a0f6bc: 51000400     	sub	w0, w0, #0x1
  a0f6c0: b9404fe1     	ldr	w1, [sp, #0x4c]
  a0f6c4: b9400021     	ldr	w1, [x1]
  a0f6c8: 6b01001f     	cmp	w0, w1
  a0f6cc: 540001c1     	b.ne	0xa0f704 <ClientDisconnect(unsigned int)+0x468>
  a0f6d0: b9406be0     	ldr	w0, [sp, #0x68]
  a0f6d4: 1118e000     	add	w0, w0, #0x638
  a0f6d8: 2a0003e0     	mov	w0, w0
  a0f6dc: b9400000     	ldr	w0, [x0]
  a0f6e0: 120c6800     	and	w0, w0, #0xfff07fff
  a0f6e4: 32110000     	orr	w0, w0, #0x8000
  a0f6e8: b90047e0     	str	w0, [sp, #0x44]
  a0f6ec: b9406be0     	ldr	w0, [sp, #0x68]
  a0f6f0: 1118e000     	add	w0, w0, #0x638
  a0f6f4: 2a0003f3     	mov	w19, w0
  a0f6f8: 910113e0     	add	x0, sp, #0x44
  a0f6fc: 97e5aeb5     	bl	0x37b1d0 <renderOptions_s ghidra_bitcast<renderOptions_s, unsigned int>(unsigned int const&)>
  a0f700: b9000260     	str	w0, [x19]
  a0f704: b9406be0     	ldr	w0, [sp, #0x68]
  a0f708: 1131c000     	add	w0, w0, #0xc70
  a0f70c: b9006be0     	str	w0, [sp, #0x68]
  a0f710: b9406be1     	ldr	w1, [sp, #0x68]
  a0f714: 900077a2     	adrp	x2, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  a0f718: b947d442     	ldr	w2, [x2, #0x7d4]
  a0f71c: 528e7500     	mov	w0, #0x73a8             // =29608
  a0f720: 72a00180     	movk	w0, #0xc, lsl #16
  a0f724: 0b000040     	add	w0, w2, w0
  a0f728: 6b00003f     	cmp	w1, w0
  a0f72c: 54fff3eb     	b.lt	0xa0f5a8 <ClientDisconnect(unsigned int)+0x30c>
  a0f730: b9402fe0     	ldr	w0, [sp, #0x2c]
  a0f734: 13057c00     	asr	w0, w0, #5
  a0f738: 531e7401     	lsl	w1, w0, #2
  a0f73c: d00077a0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a0f740: b94e5800     	ldr	w0, [x0, #0xe58]
  a0f744: 1102f000     	add	w0, w0, #0xbc
  a0f748: 0b000020     	add	w0, w1, w0
  a0f74c: b90067e0     	str	w0, [sp, #0x64]
  a0f750: 52800400     	mov	w0, #0x20               // =32
  a0f754: b90063e0     	str	w0, [sp, #0x60]
  a0f758: b94067e0     	ldr	w0, [sp, #0x64]
  a0f75c: b9400001     	ldr	w1, [x0]
  a0f760: b9402fe0     	ldr	w0, [sp, #0x2c]
  a0f764: 12001c00     	and	w0, w0, #0xff
  a0f768: 12001000     	and	w0, w0, #0x1f
  a0f76c: 52800022     	mov	w2, #0x1                // =1
  a0f770: 1ac02040     	lsl	w0, w2, w0
  a0f774: 2a2003e0     	mvn	w0, w0
  a0f778: 0a000021     	and	w1, w1, w0
  a0f77c: b94067e0     	ldr	w0, [sp, #0x64]
  a0f780: b9000001     	str	w1, [x0]
  a0f784: b94067e0     	ldr	w0, [sp, #0x64]
  a0f788: 1100c000     	add	w0, w0, #0x30
  a0f78c: b90067e0     	str	w0, [sp, #0x64]
  a0f790: b94063e0     	ldr	w0, [sp, #0x60]
  a0f794: 51000400     	sub	w0, w0, #0x1
  a0f798: b90063e0     	str	w0, [sp, #0x60]
  a0f79c: b94063e0     	ldr	w0, [sp, #0x60]
  a0f7a0: 7100001f     	cmp	w0, #0x0
  a0f7a4: 54fffda1     	b.ne	0xa0f758 <ClientDisconnect(unsigned int)+0x4bc>
  a0f7a8: 90007780     	adrp	x0, 0x18ff000 <_GLOBAL_OFFSET_TABLE_+0x2a98>
  a0f7ac: b9465c00     	ldr	w0, [x0, #0x65c]
  a0f7b0: b9400000     	ldr	w0, [x0]
  a0f7b4: f100001f     	cmp	x0, #0x0
  a0f7b8: 540007e0     	b.eq	0xa0f8b4 <ClientDisconnect(unsigned int)+0x618>
  a0f7bc: 90007780     	adrp	x0, 0x18ff000 <_GLOBAL_OFFSET_TABLE_+0x2a98>
  a0f7c0: b9465c00     	ldr	w0, [x0, #0x65c]
  a0f7c4: b9400000     	ldr	w0, [x0]
  a0f7c8: b9401000     	ldr	w0, [x0, #0x10]
  a0f7cc: 7100041f     	cmp	w0, #0x1
  a0f7d0: 540000e1     	b.ne	0xa0f7ec <ClientDisconnect(unsigned int)+0x550>
  a0f7d4: 90007780     	adrp	x0, 0x18ff000 <_GLOBAL_OFFSET_TABLE_+0x2a98>
  a0f7d8: b9465c00     	ldr	w0, [x0, #0x65c]
  a0f7dc: b9400000     	ldr	w0, [x0]
  a0f7e0: 39406000     	ldrb	w0, [x0, #0x18]
  a0f7e4: 39015fe0     	strb	w0, [sp, #0x57]
  a0f7e8: 1400000c     	b	0xa0f818 <ClientDisconnect(unsigned int)+0x57c>
  a0f7ec: 90007780     	adrp	x0, 0x18ff000 <_GLOBAL_OFFSET_TABLE_+0x2a98>
  a0f7f0: b9465c00     	ldr	w0, [x0, #0x65c]
  a0f7f4: b9400000     	ldr	w0, [x0]
  a0f7f8: b9401800     	ldr	w0, [x0, #0x18]
  a0f7fc: 94075f24     	bl	0xbe748c <atoi(char*)>
  a0f800: b90063e0     	str	w0, [sp, #0x60]
  a0f804: b94063e0     	ldr	w0, [sp, #0x60]
  a0f808: 7100001f     	cmp	w0, #0x0
  a0f80c: 1a9f07e0     	cset	w0, ne
  a0f810: 12001c00     	and	w0, w0, #0xff
  a0f814: 39015fe0     	strb	w0, [sp, #0x57]
  a0f818: 39c15fe0     	ldrsb	w0, [sp, #0x57]
  a0f81c: 7100001f     	cmp	w0, #0x0
  a0f820: 540004a0     	b.eq	0xa0f8b4 <ClientDisconnect(unsigned int)+0x618>
  a0f824: b94053e0     	ldr	w0, [sp, #0x50]
  a0f828: b940fc00     	ldr	w0, [x0, #0xfc]
  a0f82c: 12180400     	and	w0, w0, #0x300
  a0f830: 7100001f     	cmp	w0, #0x0
  a0f834: 54000400     	b.eq	0xa0f8b4 <ClientDisconnect(unsigned int)+0x618>
  a0f838: b94053e0     	ldr	w0, [sp, #0x50]
  a0f83c: b9410000     	ldr	w0, [x0, #0x100]
  a0f840: 12040000     	and	w0, w0, #0x10000000
  a0f844: 7100001f     	cmp	w0, #0x0
  a0f848: 54000361     	b.ne	0xa0f8b4 <ClientDisconnect(unsigned int)+0x618>
  a0f84c: d00077a0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a0f850: b94e5800     	ldr	w0, [x0, #0xe58]
  a0f854: b9400402     	ldr	w2, [x0, #0x4]
  a0f858: b94053e0     	ldr	w0, [sp, #0x50]
  a0f85c: 79c8e800     	ldrsh	w0, [x0, #0x474]
  a0f860: 2a0003e1     	mov	w1, w0
  a0f864: 52806380     	mov	w0, #0x31c              // =796
  a0f868: 1b007c20     	mul	w0, w1, w0
  a0f86c: 2a0203e1     	mov	w1, w2
  a0f870: 0b010000     	add	w0, w0, w1
  a0f874: 2a0003e0     	mov	w0, w0
  a0f878: b9416000     	ldr	w0, [x0, #0x160]
  a0f87c: f100001f     	cmp	x0, #0x0
  a0f880: 540001a0     	b.eq	0xa0f8b4 <ClientDisconnect(unsigned int)+0x618>
  a0f884: d00077a0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a0f888: b94e5800     	ldr	w0, [x0, #0xe58]
  a0f88c: b9400402     	ldr	w2, [x0, #0x4]
  a0f890: b94053e0     	ldr	w0, [sp, #0x50]
  a0f894: 79c8e800     	ldrsh	w0, [x0, #0x474]
  a0f898: 2a0003e1     	mov	w1, w0
  a0f89c: 52806380     	mov	w0, #0x31c              // =796
  a0f8a0: 1b007c20     	mul	w0, w1, w0
  a0f8a4: 2a0203e1     	mov	w1, w2
  a0f8a8: 0b010000     	add	w0, w0, w1
  a0f8ac: 2a0003e0     	mov	w0, w0
  a0f8b0: 9416403f     	bl	0xf9f9ac <G_ClientStopUsingTurret(gentity_t*)>
  a0f8b4: b9404fe0     	ldr	w0, [sp, #0x4c]
  a0f8b8: 9401fc3f     	bl	0xa8e9b4 <G_FreeEntity(gentity_t*)>
  a0f8bc: 900077a1     	adrp	x1, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  a0f8c0: b947d421     	ldr	w1, [x1, #0x7d4]
  a0f8c4: b9402fe2     	ldr	w2, [sp, #0x2c]
  a0f8c8: 52806380     	mov	w0, #0x31c              // =796
  a0f8cc: 1b007c40     	mul	w0, w2, w0
  a0f8d0: 11054000     	add	w0, w0, #0x150
  a0f8d4: 93407c00     	sxtw	x0, w0
  a0f8d8: 8b000020     	add	x0, x1, x0
  a0f8dc: b94053e1     	ldr	w1, [sp, #0x50]
  a0f8e0: b9000401     	str	w1, [x0, #0x4]
  a0f8e4: b94053e0     	ldr	w0, [sp, #0x50]
  a0f8e8: 97f0c302     	bl	0x6404f0 <ClientClearFields(gclient_t*)>
  a0f8ec: b94053e0     	ldr	w0, [sp, #0x50]
  a0f8f0: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  a0f8f4: b914281f     	str	wzr, [x0, #0x1428]
  a0f8f8: b94053e1     	ldr	w1, [sp, #0x50]
  a0f8fc: 528aa000     	mov	w0, #0x5500             // =21760
  a0f900: 0b000020     	add	w0, w1, w0
  a0f904: 2a0003e0     	mov	w0, w0
  a0f908: 52802402     	mov	w2, #0x120              // =288
  a0f90c: 52800001     	mov	w1, #0x0                // =0
  a0f910: 9407c90c     	bl	0xc01d40 <memset(unsigned char*, unsigned char, unsigned long)>
  a0f914: 940085ee     	bl	0xa310cc <CalculateRanks()>
  a0f918: d503201f     	nop
  a0f91c: f9400bf3     	ldr	x19, [sp, #0x10]
  a0f920: a8c77bfd     	ldp	x29, x30, [sp], #0x70
  a0f924: d65f03c0     	ret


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

00a2b3e0 <HudElem_DestroyAll()>:
  a2b3e0: a9bd7bfd     	stp	x29, x30, [sp, #-0x30]!
  a2b3e4: 910003fd     	mov	x29, sp
  a2b3e8: b9002fff     	str	wzr, [sp, #0x2c]
  a2b3ec: b9002bff     	str	wzr, [sp, #0x28]
  a2b3f0: b9402be1     	ldr	w1, [sp, #0x28]
  a2b3f4: d00076c0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2b3f8: b94e5400     	ldr	w0, [x0, #0xe54]
  a2b3fc: 1101c000     	add	w0, w0, #0x70
  a2b400: 0b000020     	add	w0, w1, w0
  a2b404: 2a0003e0     	mov	w0, w0
  a2b408: 39400000     	ldrb	w0, [x0]
  a2b40c: 7100001f     	cmp	w0, #0x0
  a2b410: 54000960     	b.eq	0xa2b53c <HudElem_DestroyAll()+0x15c>
  a2b414: d00076c0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2b418: b9461400     	ldr	w0, [x0, #0x614]
  a2b41c: 79408800     	ldrh	w0, [x0, #0x44]
  a2b420: b90027e0     	str	w0, [sp, #0x24]
  a2b424: f00076a0     	adrp	x0, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  a2b428: b949fc00     	ldr	w0, [x0, #0x9fc]
  a2b42c: b9400000     	ldr	w0, [x0]
  a2b430: 11003000     	add	w0, w0, #0xc
  a2b434: 2a0003e0     	mov	w0, w0
  a2b438: 79400400     	ldrh	w0, [x0, #0x2]
  a2b43c: 2a0003e3     	mov	w3, w0
  a2b440: b9402fe0     	ldr	w0, [sp, #0x2c]
  a2b444: 528f0f21     	mov	w1, #0x7879             // =30841
  a2b448: 72af0f01     	movk	w1, #0x7878, lsl #16
  a2b44c: 9b217c01     	smull	x1, w0, w1
  a2b450: d360fc21     	lsr	x1, x1, #32
  a2b454: 13067c21     	asr	w1, w1, #6
  a2b458: 131f7c00     	asr	w0, w0, #31
  a2b45c: 4b000020     	sub	w0, w1, w0
  a2b460: 51600000     	sub	w0, w0, #0x800, lsl #12 // =0x800000
  a2b464: 12005c00     	and	w0, w0, #0xffffff
  a2b468: 2a0003e2     	mov	w2, w0
  a2b46c: 2a0303e1     	mov	w1, w3
  a2b470: 52800000     	mov	w0, #0x0                // =0
  a2b474: 97ddc74f     	bl	0x19d1b0 <unsigned int FindVariable<scriptInstance_t__enumerators, unsigned int, unsigned int>(scriptInstance_t__enumerators, unsigned int, unsigned int)>
  a2b478: b90023e0     	str	w0, [sp, #0x20]
  a2b47c: b9001fff     	str	wzr, [sp, #0x1c]
  a2b480: 910073e0     	add	x0, sp, #0x1c
  a2b484: 97de6e71     	bl	0x1c6e48 <unnamed_type_u__alt7 ghidra_bitcast<unnamed_type_u__alt7, int>(int const&)>
  a2b488: b9001be0     	str	w0, [sp, #0x18]
  a2b48c: b94023e0     	ldr	w0, [sp, #0x20]
  a2b490: 7100001f     	cmp	w0, #0x0
  a2b494: 54000140     	b.eq	0xa2b4bc <HudElem_DestroyAll()+0xdc>
  a2b498: 900076a0     	adrp	x0, 0x18ff000 <_GLOBAL_OFFSET_TABLE_+0x2a98>
  a2b49c: b946f400     	ldr	w0, [x0, #0x6f4]
  a2b4a0: b9418001     	ldr	w1, [x0, #0x180]
  a2b4a4: b94023e0     	ldr	w0, [sp, #0x20]
  a2b4a8: 531c6c00     	lsl	w0, w0, #4
  a2b4ac: 0b010000     	add	w0, w0, w1
  a2b4b0: 2a0003e0     	mov	w0, w0
  a2b4b4: 97de6e70     	bl	0x1c6e74 <unnamed_type_u__alt7 ghidra_bitcast<unnamed_type_u__alt7, unnamed_type_u__alt7>(unnamed_type_u__alt7 const&)>
  a2b4b8: b9001be0     	str	w0, [sp, #0x18]
  a2b4bc: 910063e0     	add	x0, sp, #0x18
  a2b4c0: 97de6e78     	bl	0x1c6ea0 <unsigned int ghidra_bitcast<unsigned int, unnamed_type_u__alt7>(unnamed_type_u__alt7 const&)>
  a2b4c4: 52800003     	mov	w3, #0x0                // =0
  a2b4c8: b94027e2     	ldr	w2, [sp, #0x24]
  a2b4cc: 2a0003e1     	mov	w1, w0
  a2b4d0: 52800000     	mov	w0, #0x0                // =0
  a2b4d4: 97ddf2e2     	bl	0x1a805c <void Scr_NotifyId<scriptInstance_t__enumerators, unsigned int, unsigned int, int>(scriptInstance_t__enumerators, unsigned int, unsigned int, int)>
  a2b4d8: d00076c1     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2b4dc: b94e5421     	ldr	w1, [x1, #0xe54]
  a2b4e0: b9402be0     	ldr	w0, [sp, #0x28]
  a2b4e4: 0b000020     	add	w0, w1, w0
  a2b4e8: 2a0003e0     	mov	w0, w0
  a2b4ec: 9400031e     	bl	0xa2c164 <Scr_FreeHudElemConstStrings(game_hudelem_s*)>
  a2b4f0: b9402fe0     	ldr	w0, [sp, #0x2c]
  a2b4f4: 528f0f21     	mov	w1, #0x7879             // =30841
  a2b4f8: 72af0f01     	movk	w1, #0x7878, lsl #16
  a2b4fc: 9b217c01     	smull	x1, w0, w1
  a2b500: d360fc21     	lsr	x1, x1, #32
  a2b504: 13067c21     	asr	w1, w1, #6
  a2b508: 131f7c00     	asr	w0, w0, #31
  a2b50c: 4b000020     	sub	w0, w1, w0
  a2b510: 52800022     	mov	w2, #0x1                // =1
  a2b514: 2a0003e1     	mov	w1, w0
  a2b518: 52800000     	mov	w0, #0x0                // =0
  a2b51c: 97fbc148     	bl	0x91ba3c <Scr_FreeEntityNum(int, int, unsigned int)>
  a2b520: b9402be1     	ldr	w1, [sp, #0x28]
  a2b524: d00076c0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2b528: b94e5400     	ldr	w0, [x0, #0xe54]
  a2b52c: 1101c000     	add	w0, w0, #0x70
  a2b530: 0b000020     	add	w0, w1, w0
  a2b534: 2a0003e0     	mov	w0, w0
  a2b538: 3900001f     	strb	wzr, [x0]
  a2b53c: b9402be0     	ldr	w0, [sp, #0x28]
  a2b540: 11022000     	add	w0, w0, #0x88
  a2b544: b9002be0     	str	w0, [sp, #0x28]
  a2b548: b9402fe0     	ldr	w0, [sp, #0x2c]
  a2b54c: 11022000     	add	w0, w0, #0x88
  a2b550: b9002fe0     	str	w0, [sp, #0x2c]
  a2b554: b9402be1     	ldr	w1, [sp, #0x28]
  a2b558: 528a1be0     	mov	w0, #0x50df             // =20703
  a2b55c: 72a00040     	movk	w0, #0x2, lsl #16
  a2b560: 6b00003f     	cmp	w1, w0
  a2b564: 54fff469     	b.ls	0xa2b3f0 <HudElem_DestroyAll()+0x10>
  a2b568: 528a1c02     	mov	w2, #0x50e0             // =20704
  a2b56c: 72a00042     	movk	w2, #0x2, lsl #16
  a2b570: 52800001     	mov	w1, #0x0                // =0
  a2b574: d00076c0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2b578: b94e5400     	ldr	w0, [x0, #0xe54]
  a2b57c: 940759f1     	bl	0xc01d40 <memset(unsigned char*, unsigned char, unsigned long)>
  a2b580: d503201f     	nop
  a2b584: a8c37bfd     	ldp	x29, x30, [sp], #0x30
  a2b588: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

00a2b7b4 <HudElem_UpdateClient(gclient_t*, unsigned int, int)>:
  a2b7b4: a9ba7bfd     	stp	x29, x30, [sp, #-0x60]!
  a2b7b8: 910003fd     	mov	x29, sp
  a2b7bc: b9001fe0     	str	w0, [sp, #0x1c]
  a2b7c0: b9001be1     	str	w1, [sp, #0x18]
  a2b7c4: b90017e2     	str	w2, [sp, #0x14]
  a2b7c8: b9401fe0     	ldr	w0, [sp, #0x1c]
  a2b7cc: 112ff000     	add	w0, w0, #0xbfc
  a2b7d0: b90037e0     	str	w0, [sp, #0x34]
  a2b7d4: b90053ff     	str	wzr, [sp, #0x50]
  a2b7d8: b9401fe1     	ldr	w1, [sp, #0x1c]
  a2b7dc: 52836000     	mov	w0, #0x1b00             // =6912
  a2b7e0: 0b000020     	add	w0, w1, w0
  a2b7e4: b9003be0     	str	w0, [sp, #0x38]
  a2b7e8: b9003fff     	str	wzr, [sp, #0x3c]
  a2b7ec: d00076c0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2b7f0: b94e5400     	ldr	w0, [x0, #0xe54]
  a2b7f4: 11020000     	add	w0, w0, #0x80
  a2b7f8: b9005be0     	str	w0, [sp, #0x58]
  a2b7fc: 528022e0     	mov	w0, #0x117              // =279
  a2b800: b90033e0     	str	w0, [sp, #0x30]
  a2b804: b9405be0     	ldr	w0, [sp, #0x58]
  a2b808: 51004000     	sub	w0, w0, #0x10
  a2b80c: 2a0003e0     	mov	w0, w0
  a2b810: 39400000     	ldrb	w0, [x0]
  a2b814: 7100001f     	cmp	w0, #0x0
  a2b818: 54000ee0     	b.eq	0xa2b9f4 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x240>
  a2b81c: b9401fe0     	ldr	w0, [sp, #0x1c]
  a2b820: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  a2b824: b9550400     	ldr	w0, [x0, #0x1504]
  a2b828: b9002fe0     	str	w0, [sp, #0x2c]
  a2b82c: 39017fff     	strb	wzr, [sp, #0x5f]
  a2b830: b9402fe0     	ldr	w0, [sp, #0x2c]
  a2b834: 7100241f     	cmp	w0, #0x9
  a2b838: 54000321     	b.ne	0xa2b89c <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0xe8>
  a2b83c: b9405be0     	ldr	w0, [sp, #0x58]
  a2b840: 5100d000     	sub	w0, w0, #0x34
  a2b844: 2a0003e0     	mov	w0, w0
  a2b848: b9400000     	ldr	w0, [x0]
  a2b84c: 120f0000     	and	w0, w0, #0x20000
  a2b850: 7100001f     	cmp	w0, #0x0
  a2b854: 54000240     	b.eq	0xa2b89c <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0xe8>
  a2b858: b9405be0     	ldr	w0, [sp, #0x58]
  a2b85c: b9400001     	ldr	w1, [x0]
  a2b860: d00076c0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2b864: b94e5800     	ldr	w0, [x0, #0xe58]
  a2b868: b9400003     	ldr	w3, [x0]
  a2b86c: b9401be2     	ldr	w2, [sp, #0x18]
  a2b870: 528b0100     	mov	w0, #0x5808             // =22536
  a2b874: 1b007c40     	mul	w0, w2, w0
  a2b878: 2a0303e2     	mov	w2, w3
  a2b87c: 0b020000     	add	w0, w0, w2
  a2b880: 2a0003e0     	mov	w0, w0
  a2b884: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  a2b888: b9550400     	ldr	w0, [x0, #0x1504]
  a2b88c: 6b00003f     	cmp	w1, w0
  a2b890: 54000061     	b.ne	0xa2b89c <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0xe8>
  a2b894: 52800020     	mov	w0, #0x1                // =1
  a2b898: 39017fe0     	strb	w0, [sp, #0x5f]
  a2b89c: b9405be0     	ldr	w0, [sp, #0x58]
  a2b8a0: b9400000     	ldr	w0, [x0]
  a2b8a4: 7100001f     	cmp	w0, #0x0
  a2b8a8: 54000140     	b.eq	0xa2b8d0 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x11c>
  a2b8ac: b9405be0     	ldr	w0, [sp, #0x58]
  a2b8b0: b9400000     	ldr	w0, [x0]
  a2b8b4: b9402fe1     	ldr	w1, [sp, #0x2c]
  a2b8b8: 6b00003f     	cmp	w1, w0
  a2b8bc: 540000a0     	b.eq	0xa2b8d0 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x11c>
  a2b8c0: 39417fe0     	ldrb	w0, [sp, #0x5f]
  a2b8c4: 12000000     	and	w0, w0, #0x1
  a2b8c8: 7100001f     	cmp	w0, #0x0
  a2b8cc: 54000940     	b.eq	0xa2b9f4 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x240>
  a2b8d0: b9405be0     	ldr	w0, [sp, #0x58]
  a2b8d4: 51001000     	sub	w0, w0, #0x4
  a2b8d8: 2a0003e0     	mov	w0, w0
  a2b8dc: b9400000     	ldr	w0, [x0]
  a2b8e0: 710ffc1f     	cmp	w0, #0x3ff
  a2b8e4: 54000120     	b.eq	0xa2b908 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x154>
  a2b8e8: b9405be0     	ldr	w0, [sp, #0x58]
  a2b8ec: 51001000     	sub	w0, w0, #0x4
  a2b8f0: 2a0003e0     	mov	w0, w0
  a2b8f4: b9400000     	ldr	w0, [x0]
  a2b8f8: 2a0003e1     	mov	w1, w0
  a2b8fc: b9401be0     	ldr	w0, [sp, #0x18]
  a2b900: 6b01001f     	cmp	w0, w1
  a2b904: 54000781     	b.ne	0xa2b9f4 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x240>
  a2b908: b9405be0     	ldr	w0, [sp, #0x58]
  a2b90c: 11001000     	add	w0, w0, #0x4
  a2b910: 2a0003e0     	mov	w0, w0
  a2b914: b9400000     	ldr	w0, [x0]
  a2b918: 7100001f     	cmp	w0, #0x0
  a2b91c: 54000221     	b.ne	0xa2b960 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x1ac>
  a2b920: b94017e0     	ldr	w0, [sp, #0x14]
  a2b924: 121f0000     	and	w0, w0, #0x2
  a2b928: 7100001f     	cmp	w0, #0x0
  a2b92c: 54000640     	b.eq	0xa2b9f4 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x240>
  a2b930: b9403fe0     	ldr	w0, [sp, #0x3c]
  a2b934: 7100781f     	cmp	w0, #0x1e
  a2b938: 540005ec     	b.gt	0xa2b9f4 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x240>
  a2b93c: b9403fe0     	ldr	w0, [sp, #0x3c]
  a2b940: 11000400     	add	w0, w0, #0x1
  a2b944: b9003fe0     	str	w0, [sp, #0x3c]
  a2b948: b94037e0     	ldr	w0, [sp, #0x34]
  a2b94c: b90043e0     	str	w0, [sp, #0x40]
  a2b950: b94037e0     	ldr	w0, [sp, #0x34]
  a2b954: 1101f000     	add	w0, w0, #0x7c
  a2b958: b90037e0     	str	w0, [sp, #0x34]
  a2b95c: 14000010     	b	0xa2b99c <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x1e8>
  a2b960: b94017e0     	ldr	w0, [sp, #0x14]
  a2b964: 12000000     	and	w0, w0, #0x1
  a2b968: 7100001f     	cmp	w0, #0x0
  a2b96c: 54000440     	b.eq	0xa2b9f4 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x240>
  a2b970: b94053e0     	ldr	w0, [sp, #0x50]
  a2b974: 7100781f     	cmp	w0, #0x1e
  a2b978: 540003ec     	b.gt	0xa2b9f4 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x240>
  a2b97c: b94053e0     	ldr	w0, [sp, #0x50]
  a2b980: 11000400     	add	w0, w0, #0x1
  a2b984: b90053e0     	str	w0, [sp, #0x50]
  a2b988: b9403be0     	ldr	w0, [sp, #0x38]
  a2b98c: b90043e0     	str	w0, [sp, #0x40]
  a2b990: b9403be0     	ldr	w0, [sp, #0x38]
  a2b994: 1101f000     	add	w0, w0, #0x7c
  a2b998: b9003be0     	str	w0, [sp, #0x38]
  a2b99c: b9405be0     	ldr	w0, [sp, #0x58]
  a2b9a0: 51020000     	sub	w0, w0, #0x80
  a2b9a4: b9004fe0     	str	w0, [sp, #0x4c]
  a2b9a8: 528003e0     	mov	w0, #0x1f               // =31
  a2b9ac: b90057e0     	str	w0, [sp, #0x54]
  a2b9b0: 1400000e     	b	0xa2b9e8 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x234>
  a2b9b4: b9404fe0     	ldr	w0, [sp, #0x4c]
  a2b9b8: bd40001f     	ldr	s31, [x0]
  a2b9bc: b94043e0     	ldr	w0, [sp, #0x40]
  a2b9c0: bd00001f     	str	s31, [x0]
  a2b9c4: b9404fe0     	ldr	w0, [sp, #0x4c]
  a2b9c8: 11001000     	add	w0, w0, #0x4
  a2b9cc: b9004fe0     	str	w0, [sp, #0x4c]
  a2b9d0: b94043e0     	ldr	w0, [sp, #0x40]
  a2b9d4: 11001000     	add	w0, w0, #0x4
  a2b9d8: b90043e0     	str	w0, [sp, #0x40]
  a2b9dc: b94057e0     	ldr	w0, [sp, #0x54]
  a2b9e0: 51000400     	sub	w0, w0, #0x1
  a2b9e4: b90057e0     	str	w0, [sp, #0x54]
  a2b9e8: b94057e0     	ldr	w0, [sp, #0x54]
  a2b9ec: 7100001f     	cmp	w0, #0x0
  a2b9f0: 54fffe21     	b.ne	0xa2b9b4 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x200>
  a2b9f4: b9405be0     	ldr	w0, [sp, #0x58]
  a2b9f8: 1101e000     	add	w0, w0, #0x78
  a2b9fc: 2a0003e0     	mov	w0, w0
  a2ba00: b9400000     	ldr	w0, [x0]
  a2ba04: 13001c00     	sxtb	w0, w0
  a2ba08: 7100001f     	cmp	w0, #0x0
  a2ba0c: 54000fa0     	b.eq	0xa2bc00 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x44c>
  a2ba10: b9401fe0     	ldr	w0, [sp, #0x1c]
  a2ba14: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  a2ba18: b9550400     	ldr	w0, [x0, #0x1504]
  a2ba1c: b9002fe0     	str	w0, [sp, #0x2c]
  a2ba20: 39017fff     	strb	wzr, [sp, #0x5f]
  a2ba24: b9402fe0     	ldr	w0, [sp, #0x2c]
  a2ba28: 7100241f     	cmp	w0, #0x9
  a2ba2c: 54000361     	b.ne	0xa2ba98 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x2e4>
  a2ba30: b9405be0     	ldr	w0, [sp, #0x58]
  a2ba34: 11015000     	add	w0, w0, #0x54
  a2ba38: 2a0003e0     	mov	w0, w0
  a2ba3c: b9400000     	ldr	w0, [x0]
  a2ba40: 120f0000     	and	w0, w0, #0x20000
  a2ba44: 7100001f     	cmp	w0, #0x0
  a2ba48: 54000280     	b.eq	0xa2ba98 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x2e4>
  a2ba4c: b9405be0     	ldr	w0, [sp, #0x58]
  a2ba50: 11022000     	add	w0, w0, #0x88
  a2ba54: 2a0003e0     	mov	w0, w0
  a2ba58: b9400001     	ldr	w1, [x0]
  a2ba5c: d00076c0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2ba60: b94e5800     	ldr	w0, [x0, #0xe58]
  a2ba64: b9400003     	ldr	w3, [x0]
  a2ba68: b9401be2     	ldr	w2, [sp, #0x18]
  a2ba6c: 528b0100     	mov	w0, #0x5808             // =22536
  a2ba70: 1b007c40     	mul	w0, w2, w0
  a2ba74: 2a0303e2     	mov	w2, w3
  a2ba78: 0b020000     	add	w0, w0, w2
  a2ba7c: 2a0003e0     	mov	w0, w0
  a2ba80: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  a2ba84: b9550400     	ldr	w0, [x0, #0x1504]
  a2ba88: 6b00003f     	cmp	w1, w0
  a2ba8c: 54000061     	b.ne	0xa2ba98 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x2e4>
  a2ba90: 52800020     	mov	w0, #0x1                // =1
  a2ba94: 39017fe0     	strb	w0, [sp, #0x5f]
  a2ba98: b9405be0     	ldr	w0, [sp, #0x58]
  a2ba9c: 11022000     	add	w0, w0, #0x88
  a2baa0: 2a0003e0     	mov	w0, w0
  a2baa4: b9400000     	ldr	w0, [x0]
  a2baa8: 7100001f     	cmp	w0, #0x0
  a2baac: 54000180     	b.eq	0xa2badc <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x328>
  a2bab0: b9405be0     	ldr	w0, [sp, #0x58]
  a2bab4: 11022000     	add	w0, w0, #0x88
  a2bab8: 2a0003e0     	mov	w0, w0
  a2babc: b9400000     	ldr	w0, [x0]
  a2bac0: b9402fe1     	ldr	w1, [sp, #0x2c]
  a2bac4: 6b00003f     	cmp	w1, w0
  a2bac8: 540000a0     	b.eq	0xa2badc <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x328>
  a2bacc: 39417fe0     	ldrb	w0, [sp, #0x5f]
  a2bad0: 12000000     	and	w0, w0, #0x1
  a2bad4: 7100001f     	cmp	w0, #0x0
  a2bad8: 54000940     	b.eq	0xa2bc00 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x44c>
  a2badc: b9405be0     	ldr	w0, [sp, #0x58]
  a2bae0: 11021000     	add	w0, w0, #0x84
  a2bae4: 2a0003e0     	mov	w0, w0
  a2bae8: b9400000     	ldr	w0, [x0]
  a2baec: 710ffc1f     	cmp	w0, #0x3ff
  a2baf0: 54000120     	b.eq	0xa2bb14 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x360>
  a2baf4: b9405be0     	ldr	w0, [sp, #0x58]
  a2baf8: 11021000     	add	w0, w0, #0x84
  a2bafc: 2a0003e0     	mov	w0, w0
  a2bb00: b9400000     	ldr	w0, [x0]
  a2bb04: 2a0003e1     	mov	w1, w0
  a2bb08: b9401be0     	ldr	w0, [sp, #0x18]
  a2bb0c: 6b01001f     	cmp	w0, w1
  a2bb10: 54000781     	b.ne	0xa2bc00 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x44c>
  a2bb14: b9405be0     	ldr	w0, [sp, #0x58]
  a2bb18: 11023000     	add	w0, w0, #0x8c
  a2bb1c: 2a0003e0     	mov	w0, w0
  a2bb20: b9400000     	ldr	w0, [x0]
  a2bb24: 7100001f     	cmp	w0, #0x0
  a2bb28: 54000221     	b.ne	0xa2bb6c <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x3b8>
  a2bb2c: b94017e0     	ldr	w0, [sp, #0x14]
  a2bb30: 121f0000     	and	w0, w0, #0x2
  a2bb34: 7100001f     	cmp	w0, #0x0
  a2bb38: 54000640     	b.eq	0xa2bc00 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x44c>
  a2bb3c: b9403fe0     	ldr	w0, [sp, #0x3c]
  a2bb40: 7100781f     	cmp	w0, #0x1e
  a2bb44: 540005ec     	b.gt	0xa2bc00 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x44c>
  a2bb48: b9403fe0     	ldr	w0, [sp, #0x3c]
  a2bb4c: 11000400     	add	w0, w0, #0x1
  a2bb50: b9003fe0     	str	w0, [sp, #0x3c]
  a2bb54: b94037e0     	ldr	w0, [sp, #0x34]
  a2bb58: b90043e0     	str	w0, [sp, #0x40]
  a2bb5c: b94037e0     	ldr	w0, [sp, #0x34]
  a2bb60: 1101f000     	add	w0, w0, #0x7c
  a2bb64: b90037e0     	str	w0, [sp, #0x34]
  a2bb68: 14000010     	b	0xa2bba8 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x3f4>
  a2bb6c: b94017e0     	ldr	w0, [sp, #0x14]
  a2bb70: 12000000     	and	w0, w0, #0x1
  a2bb74: 7100001f     	cmp	w0, #0x0
  a2bb78: 54000440     	b.eq	0xa2bc00 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x44c>
  a2bb7c: b94053e0     	ldr	w0, [sp, #0x50]
  a2bb80: 7100781f     	cmp	w0, #0x1e
  a2bb84: 540003ec     	b.gt	0xa2bc00 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x44c>
  a2bb88: b94053e0     	ldr	w0, [sp, #0x50]
  a2bb8c: 11000400     	add	w0, w0, #0x1
  a2bb90: b90053e0     	str	w0, [sp, #0x50]
  a2bb94: b9403be0     	ldr	w0, [sp, #0x38]
  a2bb98: b90043e0     	str	w0, [sp, #0x40]
  a2bb9c: b9403be0     	ldr	w0, [sp, #0x38]
  a2bba0: 1101f000     	add	w0, w0, #0x7c
  a2bba4: b9003be0     	str	w0, [sp, #0x38]
  a2bba8: b9405be0     	ldr	w0, [sp, #0x58]
  a2bbac: 11002000     	add	w0, w0, #0x8
  a2bbb0: b9004be0     	str	w0, [sp, #0x48]
  a2bbb4: 528003e0     	mov	w0, #0x1f               // =31
  a2bbb8: b90057e0     	str	w0, [sp, #0x54]
  a2bbbc: 1400000e     	b	0xa2bbf4 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x440>
  a2bbc0: b9404be0     	ldr	w0, [sp, #0x48]
  a2bbc4: bd40001f     	ldr	s31, [x0]
  a2bbc8: b94043e0     	ldr	w0, [sp, #0x40]
  a2bbcc: bd00001f     	str	s31, [x0]
  a2bbd0: b9404be0     	ldr	w0, [sp, #0x48]
  a2bbd4: 11001000     	add	w0, w0, #0x4
  a2bbd8: b9004be0     	str	w0, [sp, #0x48]
  a2bbdc: b94043e0     	ldr	w0, [sp, #0x40]
  a2bbe0: 11001000     	add	w0, w0, #0x4
  a2bbe4: b90043e0     	str	w0, [sp, #0x40]
  a2bbe8: b94057e0     	ldr	w0, [sp, #0x54]
  a2bbec: 51000400     	sub	w0, w0, #0x1
  a2bbf0: b90057e0     	str	w0, [sp, #0x54]
  a2bbf4: b94057e0     	ldr	w0, [sp, #0x54]
  a2bbf8: 7100001f     	cmp	w0, #0x0
  a2bbfc: 54fffe21     	b.ne	0xa2bbc0 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x40c>
  a2bc00: b9405be0     	ldr	w0, [sp, #0x58]
  a2bc04: 11040000     	add	w0, w0, #0x100
  a2bc08: 2a0003e0     	mov	w0, w0
  a2bc0c: b9400000     	ldr	w0, [x0]
  a2bc10: 13001c00     	sxtb	w0, w0
  a2bc14: 7100001f     	cmp	w0, #0x0
  a2bc18: 54000fa0     	b.eq	0xa2be0c <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x658>
  a2bc1c: b9401fe0     	ldr	w0, [sp, #0x1c]
  a2bc20: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  a2bc24: b9550400     	ldr	w0, [x0, #0x1504]
  a2bc28: b9002fe0     	str	w0, [sp, #0x2c]
  a2bc2c: 39017fff     	strb	wzr, [sp, #0x5f]
  a2bc30: b9402fe0     	ldr	w0, [sp, #0x2c]
  a2bc34: 7100241f     	cmp	w0, #0x9
  a2bc38: 54000361     	b.ne	0xa2bca4 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x4f0>
  a2bc3c: b9405be0     	ldr	w0, [sp, #0x58]
  a2bc40: 11037000     	add	w0, w0, #0xdc
  a2bc44: 2a0003e0     	mov	w0, w0
  a2bc48: b9400000     	ldr	w0, [x0]
  a2bc4c: 120f0000     	and	w0, w0, #0x20000
  a2bc50: 7100001f     	cmp	w0, #0x0
  a2bc54: 54000280     	b.eq	0xa2bca4 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x4f0>
  a2bc58: b9405be0     	ldr	w0, [sp, #0x58]
  a2bc5c: 11044000     	add	w0, w0, #0x110
  a2bc60: 2a0003e0     	mov	w0, w0
  a2bc64: b9400001     	ldr	w1, [x0]
  a2bc68: d00076c0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2bc6c: b94e5800     	ldr	w0, [x0, #0xe58]
  a2bc70: b9400003     	ldr	w3, [x0]
  a2bc74: b9401be2     	ldr	w2, [sp, #0x18]
  a2bc78: 528b0100     	mov	w0, #0x5808             // =22536
  a2bc7c: 1b007c40     	mul	w0, w2, w0
  a2bc80: 2a0303e2     	mov	w2, w3
  a2bc84: 0b020000     	add	w0, w0, w2
  a2bc88: 2a0003e0     	mov	w0, w0
  a2bc8c: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  a2bc90: b9550400     	ldr	w0, [x0, #0x1504]
  a2bc94: 6b00003f     	cmp	w1, w0
  a2bc98: 54000061     	b.ne	0xa2bca4 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x4f0>
  a2bc9c: 52800020     	mov	w0, #0x1                // =1
  a2bca0: 39017fe0     	strb	w0, [sp, #0x5f]
  a2bca4: b9405be0     	ldr	w0, [sp, #0x58]
  a2bca8: 11044000     	add	w0, w0, #0x110
  a2bcac: 2a0003e0     	mov	w0, w0
  a2bcb0: b9400000     	ldr	w0, [x0]
  a2bcb4: 7100001f     	cmp	w0, #0x0
  a2bcb8: 54000180     	b.eq	0xa2bce8 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x534>
  a2bcbc: b9405be0     	ldr	w0, [sp, #0x58]
  a2bcc0: 11044000     	add	w0, w0, #0x110
  a2bcc4: 2a0003e0     	mov	w0, w0
  a2bcc8: b9400000     	ldr	w0, [x0]
  a2bccc: b9402fe1     	ldr	w1, [sp, #0x2c]
  a2bcd0: 6b00003f     	cmp	w1, w0
  a2bcd4: 540000a0     	b.eq	0xa2bce8 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x534>
  a2bcd8: 39417fe0     	ldrb	w0, [sp, #0x5f]
  a2bcdc: 12000000     	and	w0, w0, #0x1
  a2bce0: 7100001f     	cmp	w0, #0x0
  a2bce4: 54000940     	b.eq	0xa2be0c <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x658>
  a2bce8: b9405be0     	ldr	w0, [sp, #0x58]
  a2bcec: 11043000     	add	w0, w0, #0x10c
  a2bcf0: 2a0003e0     	mov	w0, w0
  a2bcf4: b9400000     	ldr	w0, [x0]
  a2bcf8: 710ffc1f     	cmp	w0, #0x3ff
  a2bcfc: 54000120     	b.eq	0xa2bd20 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x56c>
  a2bd00: b9405be0     	ldr	w0, [sp, #0x58]
  a2bd04: 11043000     	add	w0, w0, #0x10c
  a2bd08: 2a0003e0     	mov	w0, w0
  a2bd0c: b9400000     	ldr	w0, [x0]
  a2bd10: 2a0003e1     	mov	w1, w0
  a2bd14: b9401be0     	ldr	w0, [sp, #0x18]
  a2bd18: 6b01001f     	cmp	w0, w1
  a2bd1c: 54000781     	b.ne	0xa2be0c <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x658>
  a2bd20: b9405be0     	ldr	w0, [sp, #0x58]
  a2bd24: 11045000     	add	w0, w0, #0x114
  a2bd28: 2a0003e0     	mov	w0, w0
  a2bd2c: b9400000     	ldr	w0, [x0]
  a2bd30: 7100001f     	cmp	w0, #0x0
  a2bd34: 54000221     	b.ne	0xa2bd78 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x5c4>
  a2bd38: b94017e0     	ldr	w0, [sp, #0x14]
  a2bd3c: 121f0000     	and	w0, w0, #0x2
  a2bd40: 7100001f     	cmp	w0, #0x0
  a2bd44: 54000640     	b.eq	0xa2be0c <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x658>
  a2bd48: b9403fe0     	ldr	w0, [sp, #0x3c]
  a2bd4c: 7100781f     	cmp	w0, #0x1e
  a2bd50: 540005ec     	b.gt	0xa2be0c <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x658>
  a2bd54: b9403fe0     	ldr	w0, [sp, #0x3c]
  a2bd58: 11000400     	add	w0, w0, #0x1
  a2bd5c: b9003fe0     	str	w0, [sp, #0x3c]
  a2bd60: b94037e0     	ldr	w0, [sp, #0x34]
  a2bd64: b90043e0     	str	w0, [sp, #0x40]
  a2bd68: b94037e0     	ldr	w0, [sp, #0x34]
  a2bd6c: 1101f000     	add	w0, w0, #0x7c
  a2bd70: b90037e0     	str	w0, [sp, #0x34]
  a2bd74: 14000010     	b	0xa2bdb4 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x600>
  a2bd78: b94017e0     	ldr	w0, [sp, #0x14]
  a2bd7c: 12000000     	and	w0, w0, #0x1
  a2bd80: 7100001f     	cmp	w0, #0x0
  a2bd84: 54000440     	b.eq	0xa2be0c <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x658>
  a2bd88: b94053e0     	ldr	w0, [sp, #0x50]
  a2bd8c: 7100781f     	cmp	w0, #0x1e
  a2bd90: 540003ec     	b.gt	0xa2be0c <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x658>
  a2bd94: b94053e0     	ldr	w0, [sp, #0x50]
  a2bd98: 11000400     	add	w0, w0, #0x1
  a2bd9c: b90053e0     	str	w0, [sp, #0x50]
  a2bda0: b9403be0     	ldr	w0, [sp, #0x38]
  a2bda4: b90043e0     	str	w0, [sp, #0x40]
  a2bda8: b9403be0     	ldr	w0, [sp, #0x38]
  a2bdac: 1101f000     	add	w0, w0, #0x7c
  a2bdb0: b9003be0     	str	w0, [sp, #0x38]
  a2bdb4: b9405be0     	ldr	w0, [sp, #0x58]
  a2bdb8: 11024000     	add	w0, w0, #0x90
  a2bdbc: b9004be0     	str	w0, [sp, #0x48]
  a2bdc0: 528003e0     	mov	w0, #0x1f               // =31
  a2bdc4: b90057e0     	str	w0, [sp, #0x54]
  a2bdc8: 1400000e     	b	0xa2be00 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x64c>
  a2bdcc: b9404be0     	ldr	w0, [sp, #0x48]
  a2bdd0: bd40001f     	ldr	s31, [x0]
  a2bdd4: b94043e0     	ldr	w0, [sp, #0x40]
  a2bdd8: bd00001f     	str	s31, [x0]
  a2bddc: b9404be0     	ldr	w0, [sp, #0x48]
  a2bde0: 11001000     	add	w0, w0, #0x4
  a2bde4: b9004be0     	str	w0, [sp, #0x48]
  a2bde8: b94043e0     	ldr	w0, [sp, #0x40]
  a2bdec: 11001000     	add	w0, w0, #0x4
  a2bdf0: b90043e0     	str	w0, [sp, #0x40]
  a2bdf4: b94057e0     	ldr	w0, [sp, #0x54]
  a2bdf8: 51000400     	sub	w0, w0, #0x1
  a2bdfc: b90057e0     	str	w0, [sp, #0x54]
  a2be00: b94057e0     	ldr	w0, [sp, #0x54]
  a2be04: 7100001f     	cmp	w0, #0x0
  a2be08: 54fffe21     	b.ne	0xa2bdcc <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x618>
  a2be0c: b9405be0     	ldr	w0, [sp, #0x58]
  a2be10: 11062000     	add	w0, w0, #0x188
  a2be14: 2a0003e0     	mov	w0, w0
  a2be18: b9400000     	ldr	w0, [x0]
  a2be1c: 13001c00     	sxtb	w0, w0
  a2be20: 7100001f     	cmp	w0, #0x0
  a2be24: 54000fa0     	b.eq	0xa2c018 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x864>
  a2be28: b9401fe0     	ldr	w0, [sp, #0x1c]
  a2be2c: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  a2be30: b9550400     	ldr	w0, [x0, #0x1504]
  a2be34: b9002fe0     	str	w0, [sp, #0x2c]
  a2be38: 39017fff     	strb	wzr, [sp, #0x5f]
  a2be3c: b9402fe0     	ldr	w0, [sp, #0x2c]
  a2be40: 7100241f     	cmp	w0, #0x9
  a2be44: 54000361     	b.ne	0xa2beb0 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x6fc>
  a2be48: b9405be0     	ldr	w0, [sp, #0x58]
  a2be4c: 11059000     	add	w0, w0, #0x164
  a2be50: 2a0003e0     	mov	w0, w0
  a2be54: b9400000     	ldr	w0, [x0]
  a2be58: 120f0000     	and	w0, w0, #0x20000
  a2be5c: 7100001f     	cmp	w0, #0x0
  a2be60: 54000280     	b.eq	0xa2beb0 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x6fc>
  a2be64: b9405be0     	ldr	w0, [sp, #0x58]
  a2be68: 11066000     	add	w0, w0, #0x198
  a2be6c: 2a0003e0     	mov	w0, w0
  a2be70: b9400001     	ldr	w1, [x0]
  a2be74: d00076c0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2be78: b94e5800     	ldr	w0, [x0, #0xe58]
  a2be7c: b9400003     	ldr	w3, [x0]
  a2be80: b9401be2     	ldr	w2, [sp, #0x18]
  a2be84: 528b0100     	mov	w0, #0x5808             // =22536
  a2be88: 1b007c40     	mul	w0, w2, w0
  a2be8c: 2a0303e2     	mov	w2, w3
  a2be90: 0b020000     	add	w0, w0, w2
  a2be94: 2a0003e0     	mov	w0, w0
  a2be98: 91401000     	add	x0, x0, #0x4, lsl #12   // =0x4000
  a2be9c: b9550400     	ldr	w0, [x0, #0x1504]
  a2bea0: 6b00003f     	cmp	w1, w0
  a2bea4: 54000061     	b.ne	0xa2beb0 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x6fc>
  a2bea8: 52800020     	mov	w0, #0x1                // =1
  a2beac: 39017fe0     	strb	w0, [sp, #0x5f]
  a2beb0: b9405be0     	ldr	w0, [sp, #0x58]
  a2beb4: 11066000     	add	w0, w0, #0x198
  a2beb8: 2a0003e0     	mov	w0, w0
  a2bebc: b9400000     	ldr	w0, [x0]
  a2bec0: 7100001f     	cmp	w0, #0x0
  a2bec4: 54000180     	b.eq	0xa2bef4 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x740>
  a2bec8: b9405be0     	ldr	w0, [sp, #0x58]
  a2becc: 11066000     	add	w0, w0, #0x198
  a2bed0: 2a0003e0     	mov	w0, w0
  a2bed4: b9400000     	ldr	w0, [x0]
  a2bed8: b9402fe1     	ldr	w1, [sp, #0x2c]
  a2bedc: 6b00003f     	cmp	w1, w0
  a2bee0: 540000a0     	b.eq	0xa2bef4 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x740>
  a2bee4: 39417fe0     	ldrb	w0, [sp, #0x5f]
  a2bee8: 12000000     	and	w0, w0, #0x1
  a2beec: 7100001f     	cmp	w0, #0x0
  a2bef0: 54000940     	b.eq	0xa2c018 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x864>
  a2bef4: b9405be0     	ldr	w0, [sp, #0x58]
  a2bef8: 11065000     	add	w0, w0, #0x194
  a2befc: 2a0003e0     	mov	w0, w0
  a2bf00: b9400000     	ldr	w0, [x0]
  a2bf04: 710ffc1f     	cmp	w0, #0x3ff
  a2bf08: 54000120     	b.eq	0xa2bf2c <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x778>
  a2bf0c: b9405be0     	ldr	w0, [sp, #0x58]
  a2bf10: 11065000     	add	w0, w0, #0x194
  a2bf14: 2a0003e0     	mov	w0, w0
  a2bf18: b9400000     	ldr	w0, [x0]
  a2bf1c: 2a0003e1     	mov	w1, w0
  a2bf20: b9401be0     	ldr	w0, [sp, #0x18]
  a2bf24: 6b01001f     	cmp	w0, w1
  a2bf28: 54000781     	b.ne	0xa2c018 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x864>
  a2bf2c: b9405be0     	ldr	w0, [sp, #0x58]
  a2bf30: 11067000     	add	w0, w0, #0x19c
  a2bf34: 2a0003e0     	mov	w0, w0
  a2bf38: b9400000     	ldr	w0, [x0]
  a2bf3c: 7100001f     	cmp	w0, #0x0
  a2bf40: 54000221     	b.ne	0xa2bf84 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x7d0>
  a2bf44: b94017e0     	ldr	w0, [sp, #0x14]
  a2bf48: 121f0000     	and	w0, w0, #0x2
  a2bf4c: 7100001f     	cmp	w0, #0x0
  a2bf50: 54000640     	b.eq	0xa2c018 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x864>
  a2bf54: b9403fe0     	ldr	w0, [sp, #0x3c]
  a2bf58: 7100781f     	cmp	w0, #0x1e
  a2bf5c: 540005ec     	b.gt	0xa2c018 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x864>
  a2bf60: b9403fe0     	ldr	w0, [sp, #0x3c]
  a2bf64: 11000400     	add	w0, w0, #0x1
  a2bf68: b9003fe0     	str	w0, [sp, #0x3c]
  a2bf6c: b94037e0     	ldr	w0, [sp, #0x34]
  a2bf70: b90043e0     	str	w0, [sp, #0x40]
  a2bf74: b94037e0     	ldr	w0, [sp, #0x34]
  a2bf78: 1101f000     	add	w0, w0, #0x7c
  a2bf7c: b90037e0     	str	w0, [sp, #0x34]
  a2bf80: 14000010     	b	0xa2bfc0 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x80c>
  a2bf84: b94017e0     	ldr	w0, [sp, #0x14]
  a2bf88: 12000000     	and	w0, w0, #0x1
  a2bf8c: 7100001f     	cmp	w0, #0x0
  a2bf90: 54000440     	b.eq	0xa2c018 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x864>
  a2bf94: b94053e0     	ldr	w0, [sp, #0x50]
  a2bf98: 7100781f     	cmp	w0, #0x1e
  a2bf9c: 540003ec     	b.gt	0xa2c018 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x864>
  a2bfa0: b94053e0     	ldr	w0, [sp, #0x50]
  a2bfa4: 11000400     	add	w0, w0, #0x1
  a2bfa8: b90053e0     	str	w0, [sp, #0x50]
  a2bfac: b9403be0     	ldr	w0, [sp, #0x38]
  a2bfb0: b90043e0     	str	w0, [sp, #0x40]
  a2bfb4: b9403be0     	ldr	w0, [sp, #0x38]
  a2bfb8: 1101f000     	add	w0, w0, #0x7c
  a2bfbc: b9003be0     	str	w0, [sp, #0x38]
  a2bfc0: b9405be0     	ldr	w0, [sp, #0x58]
  a2bfc4: 11046000     	add	w0, w0, #0x118
  a2bfc8: b9004be0     	str	w0, [sp, #0x48]
  a2bfcc: 528003e0     	mov	w0, #0x1f               // =31
  a2bfd0: b90057e0     	str	w0, [sp, #0x54]
  a2bfd4: 1400000e     	b	0xa2c00c <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x858>
  a2bfd8: b9404be0     	ldr	w0, [sp, #0x48]
  a2bfdc: bd40001f     	ldr	s31, [x0]
  a2bfe0: b94043e0     	ldr	w0, [sp, #0x40]
  a2bfe4: bd00001f     	str	s31, [x0]
  a2bfe8: b9404be0     	ldr	w0, [sp, #0x48]
  a2bfec: 11001000     	add	w0, w0, #0x4
  a2bff0: b9004be0     	str	w0, [sp, #0x48]
  a2bff4: b94043e0     	ldr	w0, [sp, #0x40]
  a2bff8: 11001000     	add	w0, w0, #0x4
  a2bffc: b90043e0     	str	w0, [sp, #0x40]
  a2c000: b94057e0     	ldr	w0, [sp, #0x54]
  a2c004: 51000400     	sub	w0, w0, #0x1
  a2c008: b90057e0     	str	w0, [sp, #0x54]
  a2c00c: b94057e0     	ldr	w0, [sp, #0x54]
  a2c010: 7100001f     	cmp	w0, #0x0
  a2c014: 54fffe21     	b.ne	0xa2bfd8 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x824>
  a2c018: b9405be0     	ldr	w0, [sp, #0x58]
  a2c01c: 11088000     	add	w0, w0, #0x220
  a2c020: b9005be0     	str	w0, [sp, #0x58]
  a2c024: b94033e0     	ldr	w0, [sp, #0x30]
  a2c028: 51000400     	sub	w0, w0, #0x1
  a2c02c: b90033e0     	str	w0, [sp, #0x30]
  a2c030: b94033e0     	ldr	w0, [sp, #0x30]
  a2c034: 7100001f     	cmp	w0, #0x0
  a2c038: 54ffbe61     	b.ne	0xa2b804 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x50>
  a2c03c: b94017e0     	ldr	w0, [sp, #0x14]
  a2c040: 12000000     	and	w0, w0, #0x1
  a2c044: 7100001f     	cmp	w0, #0x0
  a2c048: 54000420     	b.eq	0xa2c0cc <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x918>
  a2c04c: b94053e0     	ldr	w0, [sp, #0x50]
  a2c050: 7100781f     	cmp	w0, #0x1e
  a2c054: 540003cc     	b.gt	0xa2c0cc <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x918>
  a2c058: b9401fe1     	ldr	w1, [sp, #0x1c]
  a2c05c: 52836000     	mov	w0, #0x1b00             // =6912
  a2c060: 0b000020     	add	w0, w1, w0
  a2c064: 2a0003e2     	mov	w2, w0
  a2c068: b94053e1     	ldr	w1, [sp, #0x50]
  a2c06c: 52800f80     	mov	w0, #0x7c               // =124
  a2c070: 1b007c20     	mul	w0, w1, w0
  a2c074: 2a0203e1     	mov	w1, w2
  a2c078: 0b010000     	add	w0, w0, w1
  a2c07c: b90047e0     	str	w0, [sp, #0x44]
  a2c080: b94047e0     	ldr	w0, [sp, #0x44]
  a2c084: 3941c000     	ldrb	w0, [x0, #0x70]
  a2c088: 7100001f     	cmp	w0, #0x0
  a2c08c: 540001e0     	b.eq	0xa2c0c8 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x914>
  a2c090: 52800f82     	mov	w2, #0x7c               // =124
  a2c094: 52800001     	mov	w1, #0x0                // =0
  a2c098: b94047e0     	ldr	w0, [sp, #0x44]
  a2c09c: 94075729     	bl	0xc01d40 <memset(unsigned char*, unsigned char, unsigned long)>
  a2c0a0: b94053e0     	ldr	w0, [sp, #0x50]
  a2c0a4: 11000400     	add	w0, w0, #0x1
  a2c0a8: b90053e0     	str	w0, [sp, #0x50]
  a2c0ac: b94047e0     	ldr	w0, [sp, #0x44]
  a2c0b0: 1101f000     	add	w0, w0, #0x7c
  a2c0b4: b90047e0     	str	w0, [sp, #0x44]
  a2c0b8: b94053e0     	ldr	w0, [sp, #0x50]
  a2c0bc: 7100781f     	cmp	w0, #0x1e
  a2c0c0: 54fffe0d     	b.le	0xa2c080 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x8cc>
  a2c0c4: 14000002     	b	0xa2c0cc <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x918>
  a2c0c8: d503201f     	nop
  a2c0cc: b94017e0     	ldr	w0, [sp, #0x14]
  a2c0d0: 121f0000     	and	w0, w0, #0x2
  a2c0d4: 7100001f     	cmp	w0, #0x0
  a2c0d8: 540003c0     	b.eq	0xa2c150 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x99c>
  a2c0dc: b9403fe0     	ldr	w0, [sp, #0x3c]
  a2c0e0: 7100781f     	cmp	w0, #0x1e
  a2c0e4: 5400036c     	b.gt	0xa2c150 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x99c>
  a2c0e8: b9401fe0     	ldr	w0, [sp, #0x1c]
  a2c0ec: 112ff000     	add	w0, w0, #0xbfc
  a2c0f0: 2a0003e2     	mov	w2, w0
  a2c0f4: b9403fe1     	ldr	w1, [sp, #0x3c]
  a2c0f8: 52800f80     	mov	w0, #0x7c               // =124
  a2c0fc: 1b007c20     	mul	w0, w1, w0
  a2c100: 2a0203e1     	mov	w1, w2
  a2c104: 0b010000     	add	w0, w0, w1
  a2c108: b90047e0     	str	w0, [sp, #0x44]
  a2c10c: b94047e0     	ldr	w0, [sp, #0x44]
  a2c110: 3941c000     	ldrb	w0, [x0, #0x70]
  a2c114: 7100001f     	cmp	w0, #0x0
  a2c118: 54000200     	b.eq	0xa2c158 <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x9a4>
  a2c11c: 52800f82     	mov	w2, #0x7c               // =124
  a2c120: 52800001     	mov	w1, #0x0                // =0
  a2c124: b94047e0     	ldr	w0, [sp, #0x44]
  a2c128: 94075706     	bl	0xc01d40 <memset(unsigned char*, unsigned char, unsigned long)>
  a2c12c: b9403fe0     	ldr	w0, [sp, #0x3c]
  a2c130: 11000400     	add	w0, w0, #0x1
  a2c134: b9003fe0     	str	w0, [sp, #0x3c]
  a2c138: b94047e0     	ldr	w0, [sp, #0x44]
  a2c13c: 1101f000     	add	w0, w0, #0x7c
  a2c140: b90047e0     	str	w0, [sp, #0x44]
  a2c144: b9403fe0     	ldr	w0, [sp, #0x3c]
  a2c148: 7100781f     	cmp	w0, #0x1e
  a2c14c: 54fffe0d     	b.le	0xa2c10c <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x958>
  a2c150: d503201f     	nop
  a2c154: 14000002     	b	0xa2c15c <HudElem_UpdateClient(gclient_t*, unsigned int, int)+0x9a8>
  a2c158: d503201f     	nop
  a2c15c: a8c67bfd     	ldp	x29, x30, [sp], #0x60
  a2c160: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

00a2a584 <GScr_NewClientHudElem()>:
  a2a584: a9be7bfd     	stp	x29, x30, [sp, #-0x20]!
  a2a588: 910003fd     	mov	x29, sp
  a2a58c: 52800000     	mov	w0, #0x0                // =0
  a2a590: 94012415     	bl	0xa735e4 <Scr_GetEntity(unsigned int)>
  a2a594: b9001fe0     	str	w0, [sp, #0x1c]
  a2a598: b9401fe0     	ldr	w0, [sp, #0x1c]
  a2a59c: b9415400     	ldr	w0, [x0, #0x154]
  a2a5a0: f100001f     	cmp	x0, #0x0
  a2a5a4: 540001c1     	b.ne	0xa2a5dc <GScr_NewClientHudElem()+0x58>
  a2a5a8: 900076a0     	adrp	x0, 0x18fe000 <_GLOBAL_OFFSET_TABLE_+0x1a98>
  a2a5ac: b9478c00     	ldr	w0, [x0, #0x78c]
  a2a5b0: 52800021     	mov	w1, #0x1                // =1
  a2a5b4: b9000c01     	str	w1, [x0, #0xc]
  a2a5b8: b0003e00     	adrp	x0, 0x11eb000 <NAN+0xa0>
  a2a5bc: 112d8001     	add	w1, w0, #0xb60
  a2a5c0: 52800000     	mov	w0, #0x0                // =0
  a2a5c4: 97eac300     	bl	0x4db1c4 <Scr_SetErrorMessage(int, char*)>
  a2a5c8: f00076c0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2a5cc: b94c0c00     	ldr	w0, [x0, #0xc0c]
  a2a5d0: 3900581f     	strb	wzr, [x0, #0x16]
  a2a5d4: 52800000     	mov	w0, #0x0                // =0
  a2a5d8: 97ea8e86     	bl	0x4cdff0 <Scr_ErrorInternal(int)>
  a2a5dc: b9401fe0     	ldr	w0, [sp, #0x1c]
  a2a5e0: b9400000     	ldr	w0, [x0]
  a2a5e4: 52800001     	mov	w1, #0x0                // =0
  a2a5e8: 94000141     	bl	0xa2aaec <HudElem_Alloc(unsigned int, int)>
  a2a5ec: b9001be0     	str	w0, [sp, #0x18]
  a2a5f0: b9401be0     	ldr	w0, [sp, #0x18]
  a2a5f4: 7100001f     	cmp	w0, #0x0
  a2a5f8: 54000141     	b.ne	0xa2a620 <GScr_NewClientHudElem()+0x9c>
  a2a5fc: b0003e00     	adrp	x0, 0x11eb000 <NAN+0xa0>
  a2a600: 112dc001     	add	w1, w0, #0xb70
  a2a604: 52800000     	mov	w0, #0x0                // =0
  a2a608: 97eac2ef     	bl	0x4db1c4 <Scr_SetErrorMessage(int, char*)>
  a2a60c: f00076c0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2a610: b94c0c00     	ldr	w0, [x0, #0xc0c]
  a2a614: 3900581f     	strb	wzr, [x0, #0x16]
  a2a618: 52800000     	mov	w0, #0x0                // =0
  a2a61c: 97ea8e75     	bl	0x4cdff0 <Scr_ErrorInternal(int)>
  a2a620: b9401be1     	ldr	w1, [sp, #0x18]
  a2a624: f00076c0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2a628: b94e5400     	ldr	w0, [x0, #0xe54]
  a2a62c: 4b000020     	sub	w0, w1, w0
  a2a630: 528f0f21     	mov	w1, #0x7879             // =30841
  a2a634: 72af0f01     	movk	w1, #0x7878, lsl #16
  a2a638: 9b217c01     	smull	x1, w0, w1
  a2a63c: d360fc21     	lsr	x1, x1, #32
  a2a640: 13067c21     	asr	w1, w1, #6
  a2a644: 131f7c00     	asr	w0, w0, #31
  a2a648: 4b000021     	sub	w1, w1, w0
  a2a64c: b00076c0     	adrp	x0, 0x1903000 <_GLOBAL_OFFSET_TABLE_+0x6a98>
  a2a650: b94b8800     	ldr	w0, [x0, #0xb88]
  a2a654: b9400000     	ldr	w0, [x0]
  a2a658: 2a0003e3     	mov	w3, w0
  a2a65c: 52800022     	mov	w2, #0x1                // =1
  a2a660: 52800000     	mov	w0, #0x0                // =0
  a2a664: 97ddcb1b     	bl	0x19d2d0 <unsigned int Scr_GetEntityId<scriptInstance_t__enumerators, int, int, unsigned int>(scriptInstance_t__enumerators, int, int, unsigned int)>
  a2a668: b90017e0     	str	w0, [sp, #0x14]
  a2a66c: b94017e1     	ldr	w1, [sp, #0x14]
  a2a670: 52800000     	mov	w0, #0x0                // =0
  a2a674: 97fbd423     	bl	0x91f700 <Scr_AddObject(int, unsigned int)>
  a2a678: d503201f     	nop
  a2a67c: a8c27bfd     	ldp	x29, x30, [sp], #0x20
  a2a680: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

00a2b2a0 <HudElem_ClientDisconnect(gentity_t*)>:
  a2b2a0: a9bd7bfd     	stp	x29, x30, [sp, #-0x30]!
  a2b2a4: 910003fd     	mov	x29, sp
  a2b2a8: b9001fe0     	str	w0, [sp, #0x1c]
  a2b2ac: b9002fff     	str	wzr, [sp, #0x2c]
  a2b2b0: b9002bff     	str	wzr, [sp, #0x28]
  a2b2b4: b9402be1     	ldr	w1, [sp, #0x28]
  a2b2b8: d00076c0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2b2bc: b94e5400     	ldr	w0, [x0, #0xe54]
  a2b2c0: 1101c000     	add	w0, w0, #0x70
  a2b2c4: 0b000020     	add	w0, w1, w0
  a2b2c8: 2a0003e0     	mov	w0, w0
  a2b2cc: 39400000     	ldrb	w0, [x0]
  a2b2d0: 7100001f     	cmp	w0, #0x0
  a2b2d4: 540006a0     	b.eq	0xa2b3a8 <HudElem_ClientDisconnect(gentity_t*)+0x108>
  a2b2d8: d00076c0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2b2dc: b94e5400     	ldr	w0, [x0, #0xe54]
  a2b2e0: 1101f001     	add	w1, w0, #0x7c
  a2b2e4: b9402be0     	ldr	w0, [sp, #0x28]
  a2b2e8: 0b000020     	add	w0, w1, w0
  a2b2ec: 2a0003e0     	mov	w0, w0
  a2b2f0: b9400001     	ldr	w1, [x0]
  a2b2f4: b9401fe0     	ldr	w0, [sp, #0x1c]
  a2b2f8: b9400000     	ldr	w0, [x0]
  a2b2fc: 6b00003f     	cmp	w1, w0
  a2b300: 54000541     	b.ne	0xa2b3a8 <HudElem_ClientDisconnect(gentity_t*)+0x108>
  a2b304: b9402fe0     	ldr	w0, [sp, #0x2c]
  a2b308: 528f0f21     	mov	w1, #0x7879             // =30841
  a2b30c: 72af0f01     	movk	w1, #0x7878, lsl #16
  a2b310: 9b217c01     	smull	x1, w0, w1
  a2b314: d360fc21     	lsr	x1, x1, #32
  a2b318: 13067c21     	asr	w1, w1, #6
  a2b31c: 131f7c00     	asr	w0, w0, #31
  a2b320: 4b000024     	sub	w4, w1, w0
  a2b324: d00076c0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2b328: b9461400     	ldr	w0, [x0, #0x614]
  a2b32c: 79408800     	ldrh	w0, [x0, #0x44]
  a2b330: 52800003     	mov	w3, #0x0                // =0
  a2b334: 2a0003e2     	mov	w2, w0
  a2b338: 52800021     	mov	w1, #0x1                // =1
  a2b33c: 2a0403e0     	mov	w0, w4
  a2b340: 97fbe1d0     	bl	0x923a80 <Scr_NotifyNum(int, unsigned int, unsigned int, unsigned int)>
  a2b344: d00076c1     	adrp	x1, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2b348: b94e5421     	ldr	w1, [x1, #0xe54]
  a2b34c: b9402be0     	ldr	w0, [sp, #0x28]
  a2b350: 0b000020     	add	w0, w1, w0
  a2b354: 2a0003e0     	mov	w0, w0
  a2b358: 94000383     	bl	0xa2c164 <Scr_FreeHudElemConstStrings(game_hudelem_s*)>
  a2b35c: b9402fe0     	ldr	w0, [sp, #0x2c]
  a2b360: 528f0f21     	mov	w1, #0x7879             // =30841
  a2b364: 72af0f01     	movk	w1, #0x7878, lsl #16
  a2b368: 9b217c01     	smull	x1, w0, w1
  a2b36c: d360fc21     	lsr	x1, x1, #32
  a2b370: 13067c21     	asr	w1, w1, #6
  a2b374: 131f7c00     	asr	w0, w0, #31
  a2b378: 4b000020     	sub	w0, w1, w0
  a2b37c: 52800022     	mov	w2, #0x1                // =1
  a2b380: 2a0003e1     	mov	w1, w0
  a2b384: 52800000     	mov	w0, #0x0                // =0
  a2b388: 97fbc1ad     	bl	0x91ba3c <Scr_FreeEntityNum(int, int, unsigned int)>
  a2b38c: b9402be1     	ldr	w1, [sp, #0x28]
  a2b390: d00076c0     	adrp	x0, 0x1905000 <_GLOBAL_OFFSET_TABLE_+0x8a98>
  a2b394: b94e5400     	ldr	w0, [x0, #0xe54]
  a2b398: 1101c000     	add	w0, w0, #0x70
  a2b39c: 0b000020     	add	w0, w1, w0
  a2b3a0: 2a0003e0     	mov	w0, w0
  a2b3a4: 3900001f     	strb	wzr, [x0]
  a2b3a8: b9402be0     	ldr	w0, [sp, #0x28]
  a2b3ac: 11022000     	add	w0, w0, #0x88
  a2b3b0: b9002be0     	str	w0, [sp, #0x28]
  a2b3b4: b9402fe0     	ldr	w0, [sp, #0x2c]
  a2b3b8: 11022000     	add	w0, w0, #0x88
  a2b3bc: b9002fe0     	str	w0, [sp, #0x2c]
  a2b3c0: b9402be1     	ldr	w1, [sp, #0x28]
  a2b3c4: 528a1be0     	mov	w0, #0x50df             // =20703
  a2b3c8: 72a00040     	movk	w0, #0x2, lsl #16
  a2b3cc: 6b00003f     	cmp	w1, w0
  a2b3d0: 54fff729     	b.ls	0xa2b2b4 <HudElem_ClientDisconnect(gentity_t*)+0x14>
  a2b3d4: d503201f     	nop
  a2b3d8: a8c37bfd     	ldp	x29, x30, [sp], #0x30
  a2b3dc: d65f03c0     	ret


/tmp/opencode/t6/apk/assets/guest/t6zm_guest.elf:	file format elf32-unknown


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

  572750: 7101a81f     	cmp	w0, #0x6a
  572754: 54050e40     	b.eq	0x57c91c <VM_Execute(int)+0xa6d4>
  572758: 7101a81f     	cmp	w0, #0x6a
  57275c: 54ffe98c     	b.gt	0x57248c <VM_Execute(int)+0x244>
  572760: 7101a41f     	cmp	w0, #0x69
  572764: 54050c00     	b.eq	0x57c8e4 <VM_Execute(int)+0xa69c>
  572768: 7101a41f     	cmp	w0, #0x69
  57276c: 54ffe90c     	b.gt	0x57248c <VM_Execute(int)+0x244>
  572770: 7101a01f     	cmp	w0, #0x68
  572774: 540509c0     	b.eq	0x57c8ac <VM_Execute(int)+0xa664>
  572778: 7101a01f     	cmp	w0, #0x68
  57277c: 54ffe88c     	b.gt	0x57248c <VM_Execute(int)+0x244>
  57c8ac: b94a83e0     	ldr	w0, [sp, #0xa80]
  57c8b0: b9038be0     	str	w0, [sp, #0x388]
  57c8b4: 910df3e0     	add	x0, sp, #0x37c
  57c8b8: f940abe1     	ldr	x1, [sp, #0x150]
  57c8bc: b3407c01     	bfxil	x1, x0, #0, #32
  57c8c0: 910e13e0     	add	x0, sp, #0x384
  57c8c4: b3607c01     	bfi	x1, x0, #32, #32
  57c8c8: f900abe1     	str	x1, [sp, #0x150]
  57c8cc: 912b03e0     	add	x0, sp, #0xac0
  57c8d0: 52800002     	mov	w2, #0x0                // =0
  57c8d4: 94000f27     	bl	0x580570 <void ghidra_detail::reg_capture<VM_Execute(int)::'lambda132'()>(ghidra_regs&, VM_Execute(int)::'lambda132'(), long)>
  57c8d8: b9438be0     	ldr	w0, [sp, #0x388]
  57c8dc: b90a83e0     	str	w0, [sp, #0xa80]
  57c8e0: 17ffd6eb     	b	0x57248c <VM_Execute(int)+0x244>
  57c8e4: b94a83e0     	ldr	w0, [sp, #0xa80]
  57c8e8: b9038be0     	str	w0, [sp, #0x388]
  57c8ec: 910df3e0     	add	x0, sp, #0x37c
  57c8f0: f940a7e1     	ldr	x1, [sp, #0x148]
  57c8f4: b3407c01     	bfxil	x1, x0, #0, #32
  57c8f8: 910e13e0     	add	x0, sp, #0x384
  57c8fc: b3607c01     	bfi	x1, x0, #32, #32
  57c900: f900a7e1     	str	x1, [sp, #0x148]
  57c904: 912b03e0     	add	x0, sp, #0xac0
  57c908: 52800002     	mov	w2, #0x0                // =0
  57c90c: 94000f23     	bl	0x580598 <void ghidra_detail::reg_capture<VM_Execute(int)::'lambda133'()>(ghidra_regs&, VM_Execute(int)::'lambda133'(), long)>
  57c910: b9438be0     	ldr	w0, [sp, #0x388]
  57c914: b90a83e0     	str	w0, [sp, #0xa80]
  57c918: 17ffd6dd     	b	0x57248c <VM_Execute(int)+0x244>
  57c91c: b94a83e0     	ldr	w0, [sp, #0xa80]
  57c920: b9038be0     	str	w0, [sp, #0x388]
  57c924: 910df3e0     	add	x0, sp, #0x37c
  57c928: f940a3e1     	ldr	x1, [sp, #0x140]
  57c92c: b3407c01     	bfxil	x1, x0, #0, #32
  57c930: 910e13e0     	add	x0, sp, #0x384
  57c934: b3607c01     	bfi	x1, x0, #32, #32
  57c938: f900a3e1     	str	x1, [sp, #0x140]
  57c93c: 912b03e0     	add	x0, sp, #0xac0
  57c940: 52800002     	mov	w2, #0x0                // =0
  57c944: 94000f1f     	bl	0x5805c0 <void ghidra_detail::reg_capture<VM_Execute(int)::'lambda134'()>(ghidra_regs&, VM_Execute(int)::'lambda134'(), long)>
  57c948: b9438be0     	ldr	w0, [sp, #0x388]
  57c94c: b90a83e0     	str	w0, [sp, #0xa80]
  57c950: 17ffd6cf     	b	0x57248c <VM_Execute(int)+0x244>
  571924: a9be7bfd     	stp	x29, x30, [sp, #-0x20]!
  571928: 910003fd     	mov	x29, sp
  57192c: b9001fe0     	str	w0, [sp, #0x1c]
  571930: b9401fe0     	ldr	w0, [sp, #0x1c]
  571934: b9400000     	ldr	w0, [x0]
  571938: b9400002     	ldr	w2, [x0]
  57193c: b9401fe0     	ldr	w0, [sp, #0x1c]
  571940: b9400400     	ldr	w0, [x0, #0x4]
  571944: b9400000     	ldr	w0, [x0]
  571948: 2a0003e1     	mov	w1, w0
  57194c: 2a0203e0     	mov	w0, w2
  571950: 97fd7880     	bl	0x4cfb50 <Scr_GetDvar(int, VariableValue*)>
  571954: a8c27bfd     	ldp	x29, x30, [sp], #0x20
  571958: d65f03c0     	ret
  57195c: a9be7bfd     	stp	x29, x30, [sp, #-0x20]!
  571960: 910003fd     	mov	x29, sp
  571964: b9001fe0     	str	w0, [sp, #0x1c]
  571968: b9401fe0     	ldr	w0, [sp, #0x1c]
  57196c: b9400000     	ldr	w0, [x0]
  571970: b9400002     	ldr	w2, [x0]
  571974: b9401fe0     	ldr	w0, [sp, #0x1c]
  571978: b9400400     	ldr	w0, [x0, #0x4]
  57197c: b9400000     	ldr	w0, [x0]
  571980: 2a0003e1     	mov	w1, w0
  571984: 2a0203e0     	mov	w0, w2
  571988: 97fd7c7d     	bl	0x4d0b7c <Scr_GetDvarInt(int, VariableValue*)>
  57198c: a8c27bfd     	ldp	x29, x30, [sp], #0x20
  571990: d65f03c0     	ret
  571994: a9be7bfd     	stp	x29, x30, [sp, #-0x20]!
  571998: 910003fd     	mov	x29, sp
  57199c: b9001fe0     	str	w0, [sp, #0x1c]
  5719a0: b9401fe0     	ldr	w0, [sp, #0x1c]
  5719a4: b9400000     	ldr	w0, [x0]
  5719a8: b9400002     	ldr	w2, [x0]
  5719ac: b9401fe0     	ldr	w0, [sp, #0x1c]
  5719b0: b9400400     	ldr	w0, [x0, #0x4]
  5719b4: b9400000     	ldr	w0, [x0]
  5719b8: 2a0003e1     	mov	w1, w0
  5719bc: 2a0203e0     	mov	w0, w2
  5719c0: 97fd7bda     	bl	0x4d0928 <Scr_GetDvarFloat(int, VariableValue*)>
  5719c4: a8c27bfd     	ldp	x29, x30, [sp], #0x20
  5719c8: d65f03c0     	ret
  5719cc: a9be7bfd     	stp	x29, x30, [sp, #-0x20]!
  580570: a9be7bfd     	stp	x29, x30, [sp, #-0x20]!
  580574: 910003fd     	mov	x29, sp
  580578: b9001fe0     	str	w0, [sp, #0x1c]
  58057c: f9000be1     	str	x1, [sp, #0x10]
  580580: b9001be2     	str	w2, [sp, #0x18]
  580584: 910043e0     	add	x0, sp, #0x10
  580588: 97ffc4e7     	bl	0x571924 <VM_Execute(int)::'lambda132'()::operator()() const>
  58058c: d503201f     	nop
  580590: a8c27bfd     	ldp	x29, x30, [sp], #0x20
  580594: d65f03c0     	ret
  580598: a9be7bfd     	stp	x29, x30, [sp, #-0x20]!
  58059c: 910003fd     	mov	x29, sp
  5805a0: b9001fe0     	str	w0, [sp, #0x1c]
  5805a4: f9000be1     	str	x1, [sp, #0x10]
  5805a8: b9001be2     	str	w2, [sp, #0x18]
  5805ac: 910043e0     	add	x0, sp, #0x10
  5805b0: 97ffc4eb     	bl	0x57195c <VM_Execute(int)::'lambda133'()::operator()() const>
  5805b4: d503201f     	nop
  5805b8: a8c27bfd     	ldp	x29, x30, [sp], #0x20
  5805bc: d65f03c0     	ret
  5805c0: a9be7bfd     	stp	x29, x30, [sp, #-0x20]!
  5805c4: 910003fd     	mov	x29, sp
  5805c8: b9001fe0     	str	w0, [sp, #0x1c]
  5805cc: f9000be1     	str	x1, [sp, #0x10]
  5805d0: b9001be2     	str	w2, [sp, #0x18]
  5805d4: 910043e0     	add	x0, sp, #0x10
  5805d8: 97ffc4ef     	bl	0x571994 <VM_Execute(int)::'lambda134'()::operator()() const>
  5805dc: d503201f     	nop
  5805e0: a8c27bfd     	ldp	x29, x30, [sp], #0x20
  5805e4: d65f03c0     	ret
  a41c2c: 52800020     	mov	w0, #0x1                // =1
  a41c30: 97ffeed6     	bl	0xa3d788 <G_FreeEntities(bool)>
  a41c34: 97ffa5eb     	bl	0xa2b3e0 <HudElem_DestroyAll()>
  a41c38: 9410a9eb     	bl	0xe6c3e4 <Path_Shutdown()>
  a56d2c: 52800000     	mov	w0, #0x0                // =0
  a56d30: 97ff9a96     	bl	0xa3d788 <G_FreeEntities(bool)>
  a56d34: 90007560     	adrp	x0, 0x1902000 <_GLOBAL_OFFSET_TABLE_+0x5a98>
  a56d38: b94fec00     	ldr	w0, [x0, #0xfec]
  a56d3c: b9400000     	ldr	w0, [x0]
  a56d40: 52800002     	mov	w2, #0x0                // =0
  a56d44: 52800021     	mov	w1, #0x1                // =1
  a56d48: 97fd4487     	bl	0x9a7f64 <Dvar_SetIntFromSource(dvar_t*, int, int)>
  a56d4c: 97ff51a5     	bl	0xa2b3e0 <HudElem_DestroyAll()>
