
/home/elo/.hermes/evidence/t6requiem-2.3-apk/extracted/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

0077ca10 <GScr_BoundsWouldTelefrag()>:
  77ca10: a9bd7bfd     	stp	x29, x30, [sp, #-0x30]!
  77ca14: 910003fd     	mov	x29, sp
  77ca18: 910083e0     	add	x0, sp, #0x20
  77ca1c: 2a0003e2     	mov	w2, w0
  77ca20: 52800001     	mov	w1, #0x0                // =0
  77ca24: 52800000     	mov	w0, #0x0                // =0
  77ca28: 9406b1b3     	bl	0x9290f4 <Scr_GetVector(int, unsigned int, vec3_t*)>
  77ca2c: 910043e0     	add	x0, sp, #0x10
  77ca30: 2a0003e2     	mov	w2, w0
  77ca34: 52800021     	mov	w1, #0x1                // =1
  77ca38: 52800000     	mov	w0, #0x0                // =0
  77ca3c: 9406b1ae     	bl	0x9290f4 <Scr_GetVector(int, unsigned int, vec3_t*)>
  77ca40: 910043e1     	add	x1, sp, #0x10
  77ca44: 910083e0     	add	x0, sp, #0x20
  77ca48: 97f18794     	bl	0x3de898 <_Scr_BoundsWouldTelefrag(vec3_t*, vec3_t*)>
  77ca4c: d503201f     	nop
  77ca50: a8c37bfd     	ldp	x29, x30, [sp], #0x30
  77ca54: d65f03c0     	ret
