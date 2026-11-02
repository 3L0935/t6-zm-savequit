
/tmp/owl-getfunction-guest.elf:	file format elf32-unknown

Disassembly of section .text:

0090b8dc <scrpluto_getFunction_sv()>:
  90b8dc: a9bf7bfd     	stp	x29, x30, [sp, #-0x10]!
  90b8e0: 910003fd     	mov	x29, sp
  90b8e4: 52800000     	mov	w0, #0x0                // =0
  90b8e8: 97ffff16     	bl	0x90b540 <scrpluto_getFunction(int)>
  90b8ec: d503201f     	nop
  90b8f0: a8c17bfd     	ldp	x29, x30, [sp], #0x10
  90b8f4: d65f03c0     	ret
