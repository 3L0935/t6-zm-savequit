
/home/elo/.hermes/evidence/t6requiem-2.3-apk/extracted/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

00796cbc <GScr_positionWouldTelefrag()>:
  796cbc: a9bc7bfd     	stp	x29, x30, [sp, #-0x40]!
  796cc0: 910003fd     	mov	x29, sp
  796cc4: 9100c3e0     	add	x0, sp, #0x30
  796cc8: 2a0003e2     	mov	w2, w0
  796ccc: 52800001     	mov	w1, #0x0                // =0
  796cd0: 52800000     	mov	w0, #0x0                // =0
  796cd4: 94064908     	bl	0x9290f4 <Scr_GetVector(int, unsigned int, vec3_t*)>
  796cd8: bd4033fe     	ldr	s30, [sp, #0x30]
  796cdc: f0008e40     	adrp	x0, 0x1961000 <_GLOBAL_OFFSET_TABLE_+0xa670>
  796ce0: b94c2000     	ldr	w0, [x0, #0xc20]
  796ce4: bd40001f     	ldr	s31, [x0]
  796ce8: 1e3f3bdf     	fsub	s31, s30, s31
  796cec: bd0023ff     	str	s31, [sp, #0x20]
  796cf0: bd4037fe     	ldr	s30, [sp, #0x34]
  796cf4: f0008e40     	adrp	x0, 0x1961000 <_GLOBAL_OFFSET_TABLE_+0xa670>
  796cf8: b94c2000     	ldr	w0, [x0, #0xc20]
  796cfc: bd40001f     	ldr	s31, [x0]
  796d00: 1e3f3bdf     	fsub	s31, s30, s31
  796d04: bd0027ff     	str	s31, [sp, #0x24]
  796d08: bd403bff     	ldr	s31, [sp, #0x38]
  796d0c: bd002bff     	str	s31, [sp, #0x28]
  796d10: bd403bfe     	ldr	s30, [sp, #0x38]
  796d14: b0008e40     	adrp	x0, 0x195f000 <_GLOBAL_OFFSET_TABLE_+0x8670>
  796d18: b9438000     	ldr	w0, [x0, #0x380]
  796d1c: bd40081f     	ldr	s31, [x0, #0x8]
  796d20: 1e3f2bdf     	fadd	s31, s30, s31
  796d24: bd001bff     	str	s31, [sp, #0x18]
  796d28: bd4033fe     	ldr	s30, [sp, #0x30]
  796d2c: f0008e40     	adrp	x0, 0x1961000 <_GLOBAL_OFFSET_TABLE_+0xa670>
  796d30: b94c2000     	ldr	w0, [x0, #0xc20]
  796d34: bd40001f     	ldr	s31, [x0]
  796d38: 1e3f2bdf     	fadd	s31, s30, s31
  796d3c: bd0013ff     	str	s31, [sp, #0x10]
  796d40: bd4037fe     	ldr	s30, [sp, #0x34]
  796d44: f0008e40     	adrp	x0, 0x1961000 <_GLOBAL_OFFSET_TABLE_+0xa670>
  796d48: b94c2000     	ldr	w0, [x0, #0xc20]
  796d4c: bd40001f     	ldr	s31, [x0]
  796d50: 1e3f2bdf     	fadd	s31, s30, s31
  796d54: bd0017ff     	str	s31, [sp, #0x14]
  796d58: 910043e1     	add	x1, sp, #0x10
  796d5c: 910083e0     	add	x0, sp, #0x20
  796d60: 97f11ece     	bl	0x3de898 <_Scr_BoundsWouldTelefrag(vec3_t*, vec3_t*)>
  796d64: d503201f     	nop
  796d68: a8c47bfd     	ldp	x29, x30, [sp], #0x40
  796d6c: d65f03c0     	ret
