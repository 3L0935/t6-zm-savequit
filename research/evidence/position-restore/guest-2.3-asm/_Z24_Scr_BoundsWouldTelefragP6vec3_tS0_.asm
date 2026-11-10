
/home/elo/.hermes/evidence/t6requiem-2.3-apk/extracted/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

003de898 <_Scr_BoundsWouldTelefrag(vec3_t*, vec3_t*)>:
  3de898: d282080c     	mov	x12, #0x1040            // =4160
  3de89c: cb2c63ff     	sub	sp, sp, x12
  3de8a0: a9007bfd     	stp	x29, x30, [sp]
  3de8a4: 910003fd     	mov	x29, sp
  3de8a8: b9001fe0     	str	w0, [sp, #0x1c]
  3de8ac: b9001be1     	str	w1, [sp, #0x18]
  3de8b0: 528e7f40     	mov	w0, #0x73fa             // =29690
  3de8b4: 72a00ba0     	movk	w0, #0x5d, lsl #16
  3de8b8: b9103be0     	str	w0, [sp, #0x1038]
  3de8bc: b9401fe0     	ldr	w0, [sp, #0x1c]
  3de8c0: b91023e0     	str	w0, [sp, #0x1020]
  3de8c4: 910083e0     	add	x0, sp, #0x20
  3de8c8: b9102be0     	str	w0, [sp, #0x1028]
  3de8cc: b9102fff     	str	wzr, [sp, #0x102c]
  3de8d0: 52808000     	mov	w0, #0x400              // =1024
  3de8d4: b91033e0     	str	w0, [sp, #0x1030]
  3de8d8: 52a05000     	mov	w0, #0x2800000          // =41943040
  3de8dc: b91037e0     	str	w0, [sp, #0x1034]
  3de8e0: b9401be0     	ldr	w0, [sp, #0x18]
  3de8e4: b91027e0     	str	w0, [sp, #0x1024]
  3de8e8: 914007e0     	add	x0, sp, #0x1, lsl #12   // =0x1000
  3de8ec: 91008000     	add	x0, x0, #0x20
  3de8f0: 2a0003e1     	mov	w1, w0
  3de8f4: 52800020     	mov	w0, #0x1                // =1
  3de8f8: 94099de8     	bl	0x646098 <CM_AreaEntities_r(unsigned int, areaParms_t*)>
  3de8fc: b9103fff     	str	wzr, [sp, #0x103c]
  3de900: b9502fe0     	ldr	w0, [sp, #0x102c]
  3de904: 7100001f     	cmp	w0, #0x0
  3de908: 54000c4d     	b.le	0x3dea90 <_Scr_BoundsWouldTelefrag(vec3_t*, vec3_t*)+0x1f8>
  3de90c: b9503fe0     	ldr	w0, [sp, #0x103c]
  3de910: 531e7400     	lsl	w0, w0, #2
  3de914: 93407c00     	sxtw	x0, w0
  3de918: 910083e1     	add	x1, sp, #0x20
  3de91c: b8606822     	ldr	w2, [x1, x0]
  3de920: f000abe1     	adrp	x1, 0x195d000 <_GLOBAL_OFFSET_TABLE_+0x6670>
  3de924: b94c1c21     	ldr	w1, [x1, #0xc1c]
  3de928: 52806380     	mov	w0, #0x31c              // =796
  3de92c: 1b007c40     	mul	w0, w2, w0
  3de930: 11054000     	add	w0, w0, #0x150
  3de934: 93407c00     	sxtw	x0, w0
  3de938: 8b000020     	add	x0, x1, x0
  3de93c: b9400400     	ldr	w0, [x0, #0x4]
  3de940: f100001f     	cmp	x0, #0x0
  3de944: 54000220     	b.eq	0x3de988 <_Scr_BoundsWouldTelefrag(vec3_t*, vec3_t*)+0xf0>
  3de948: b9503fe0     	ldr	w0, [sp, #0x103c]
  3de94c: 531e7400     	lsl	w0, w0, #2
  3de950: 93407c00     	sxtw	x0, w0
  3de954: 910083e1     	add	x1, sp, #0x20
  3de958: b8606822     	ldr	w2, [x1, x0]
  3de95c: f000abe1     	adrp	x1, 0x195d000 <_GLOBAL_OFFSET_TABLE_+0x6670>
  3de960: b94c1c21     	ldr	w1, [x1, #0xc1c]
  3de964: 52806380     	mov	w0, #0x31c              // =796
  3de968: 1b007c40     	mul	w0, w2, w0
  3de96c: 11054000     	add	w0, w0, #0x150
  3de970: 93407c00     	sxtw	x0, w0
  3de974: 8b000020     	add	x0, x1, x0
  3de978: b9400400     	ldr	w0, [x0, #0x4]
  3de97c: b9400400     	ldr	w0, [x0, #0x4]
  3de980: 7100241f     	cmp	w0, #0x9
  3de984: 5400020d     	b.le	0x3de9c4 <_Scr_BoundsWouldTelefrag(vec3_t*, vec3_t*)+0x12c>
  3de988: b9503fe0     	ldr	w0, [sp, #0x103c]
  3de98c: 531e7400     	lsl	w0, w0, #2
  3de990: 93407c00     	sxtw	x0, w0
  3de994: 910083e1     	add	x1, sp, #0x20
  3de998: b8606822     	ldr	w2, [x1, x0]
  3de99c: f000abe1     	adrp	x1, 0x195d000 <_GLOBAL_OFFSET_TABLE_+0x6670>
  3de9a0: b94c1c21     	ldr	w1, [x1, #0xc1c]
  3de9a4: 52806380     	mov	w0, #0x31c              // =796
  3de9a8: 1b007c40     	mul	w0, w2, w0
  3de9ac: 11034000     	add	w0, w0, #0xd0
  3de9b0: 93407c00     	sxtw	x0, w0
  3de9b4: 8b000020     	add	x0, x1, x0
  3de9b8: 79c01000     	ldrsh	w0, [x0, #0x8]
  3de9bc: 7100381f     	cmp	w0, #0xe
  3de9c0: 540005a1     	b.ne	0x3dea74 <_Scr_BoundsWouldTelefrag(vec3_t*, vec3_t*)+0x1dc>
  3de9c4: d000ac00     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  3de9c8: b9406400     	ldr	w0, [x0, #0x64]
  3de9cc: b9401c00     	ldr	w0, [x0, #0x1c]
  3de9d0: 7100001f     	cmp	w0, #0x0
  3de9d4: 54000060     	b.eq	0x3de9e0 <_Scr_BoundsWouldTelefrag(vec3_t*, vec3_t*)+0x148>
  3de9d8: 52800000     	mov	w0, #0x0                // =0
  3de9dc: 941520bd     	bl	0x926cd0 <Scr_ClearOutParams(int)>
  3de9e0: d000ac00     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  3de9e4: b9406400     	ldr	w0, [x0, #0x64]
  3de9e8: b9401001     	ldr	w1, [x0, #0x10]
  3de9ec: d000ac00     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  3de9f0: b9406400     	ldr	w0, [x0, #0x64]
  3de9f4: b9400400     	ldr	w0, [x0, #0x4]
  3de9f8: 6b00003f     	cmp	w1, w0
  3de9fc: 54000081     	b.ne	0x3dea0c <_Scr_BoundsWouldTelefrag(vec3_t*, vec3_t*)+0x174>
  3dea00: f0006fe0     	adrp	x0, 0x11dd000 <NAN+0x378>
  3dea04: 1124c000     	add	w0, w0, #0x930
  3dea08: 94303daf     	bl	0xfee0c4 <Sys_Error(char*, ...)>
  3dea0c: d000ac00     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  3dea10: b9406400     	ldr	w0, [x0, #0x64]
  3dea14: b9401000     	ldr	w0, [x0, #0x10]
  3dea18: 11002000     	add	w0, w0, #0x8
  3dea1c: 2a0003e1     	mov	w1, w0
  3dea20: d000ac00     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  3dea24: b9406400     	ldr	w0, [x0, #0x64]
  3dea28: b9001001     	str	w1, [x0, #0x10]
  3dea2c: d000ac00     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  3dea30: b9406400     	ldr	w0, [x0, #0x64]
  3dea34: b9401800     	ldr	w0, [x0, #0x18]
  3dea38: 11000401     	add	w1, w0, #0x1
  3dea3c: d000ac00     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  3dea40: b9406400     	ldr	w0, [x0, #0x64]
  3dea44: b9001801     	str	w1, [x0, #0x18]
  3dea48: d000ac00     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  3dea4c: b9406400     	ldr	w0, [x0, #0x64]
  3dea50: b9401000     	ldr	w0, [x0, #0x10]
  3dea54: 528000e1     	mov	w1, #0x7                // =7
  3dea58: b9000001     	str	w1, [x0]
  3dea5c: d000ac00     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  3dea60: b9406400     	ldr	w0, [x0, #0x64]
  3dea64: b9401000     	ldr	w0, [x0, #0x10]
  3dea68: 52800021     	mov	w1, #0x1                // =1
  3dea6c: b9000401     	str	w1, [x0, #0x4]
  3dea70: 14000033     	b	0x3deb3c <_Scr_BoundsWouldTelefrag(vec3_t*, vec3_t*)+0x2a4>
  3dea74: b9503fe0     	ldr	w0, [sp, #0x103c]
  3dea78: 11000400     	add	w0, w0, #0x1
  3dea7c: b9103fe0     	str	w0, [sp, #0x103c]
  3dea80: b9502fe0     	ldr	w0, [sp, #0x102c]
  3dea84: b9503fe1     	ldr	w1, [sp, #0x103c]
  3dea88: 6b00003f     	cmp	w1, w0
  3dea8c: 54fff40b     	b.lt	0x3de90c <_Scr_BoundsWouldTelefrag(vec3_t*, vec3_t*)+0x74>
  3dea90: d000ac00     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  3dea94: b9406400     	ldr	w0, [x0, #0x64]
  3dea98: b9401c00     	ldr	w0, [x0, #0x1c]
  3dea9c: 7100001f     	cmp	w0, #0x0
  3deaa0: 54000060     	b.eq	0x3deaac <_Scr_BoundsWouldTelefrag(vec3_t*, vec3_t*)+0x214>
  3deaa4: 52800000     	mov	w0, #0x0                // =0
  3deaa8: 9415208a     	bl	0x926cd0 <Scr_ClearOutParams(int)>
  3deaac: d000ac00     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  3deab0: b9406400     	ldr	w0, [x0, #0x64]
  3deab4: b9401001     	ldr	w1, [x0, #0x10]
  3deab8: d000ac00     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  3deabc: b9406400     	ldr	w0, [x0, #0x64]
  3deac0: b9400400     	ldr	w0, [x0, #0x4]
  3deac4: 6b00003f     	cmp	w1, w0
  3deac8: 54000081     	b.ne	0x3dead8 <_Scr_BoundsWouldTelefrag(vec3_t*, vec3_t*)+0x240>
  3deacc: f0006fe0     	adrp	x0, 0x11dd000 <NAN+0x378>
  3dead0: 1124c000     	add	w0, w0, #0x930
  3dead4: 94303d7c     	bl	0xfee0c4 <Sys_Error(char*, ...)>
  3dead8: d000ac00     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  3deadc: b9406400     	ldr	w0, [x0, #0x64]
  3deae0: b9401000     	ldr	w0, [x0, #0x10]
  3deae4: 11002000     	add	w0, w0, #0x8
  3deae8: 2a0003e1     	mov	w1, w0
  3deaec: d000ac00     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  3deaf0: b9406400     	ldr	w0, [x0, #0x64]
  3deaf4: b9001001     	str	w1, [x0, #0x10]
  3deaf8: d000ac00     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  3deafc: b9406400     	ldr	w0, [x0, #0x64]
  3deb00: b9401800     	ldr	w0, [x0, #0x18]
  3deb04: 11000401     	add	w1, w0, #0x1
  3deb08: d000ac00     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  3deb0c: b9406400     	ldr	w0, [x0, #0x64]
  3deb10: b9001801     	str	w1, [x0, #0x18]
  3deb14: d000ac00     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  3deb18: b9406400     	ldr	w0, [x0, #0x64]
  3deb1c: b9401000     	ldr	w0, [x0, #0x10]
  3deb20: 528000e1     	mov	w1, #0x7                // =7
  3deb24: b9000001     	str	w1, [x0]
  3deb28: d000ac00     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  3deb2c: b9406400     	ldr	w0, [x0, #0x64]
  3deb30: b9401000     	ldr	w0, [x0, #0x10]
  3deb34: b900041f     	str	wzr, [x0, #0x4]
  3deb38: d503201f     	nop
  3deb3c: a9407bfd     	ldp	x29, x30, [sp]
  3deb40: d282080c     	mov	x12, #0x1040            // =4160
  3deb44: 8b2c63ff     	add	sp, sp, x12
  3deb48: d65f03c0     	ret
