
/home/elo/.hermes/evidence/t6requiem-2.3-apk/extracted/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

004d8fdc <Scr_PlayerPhysicsTrace()>:
  4d8fdc: a9b57bfd     	stp	x29, x30, [sp, #-0xb0]!
  4d8fe0: 910003fd     	mov	x29, sp
  4d8fe4: 910043e0     	add	x0, sp, #0x10
  4d8fe8: b900afe0     	str	w0, [sp, #0xac]
  4d8fec: 910043e0     	add	x0, sp, #0x10
  4d8ff0: 11004000     	add	w0, w0, #0x10
  4d8ff4: b900abe0     	str	w0, [sp, #0xa8]
  4d8ff8: b940afe0     	ldr	w0, [sp, #0xac]
  4d8ffc: b900001f     	str	wzr, [x0]
  4d9000: b940afe0     	ldr	w0, [sp, #0xac]
  4d9004: b900041f     	str	wzr, [x0, #0x4]
  4d9008: b940afe0     	ldr	w0, [sp, #0xac]
  4d900c: b900081f     	str	wzr, [x0, #0x8]
  4d9010: b940afe0     	ldr	w0, [sp, #0xac]
  4d9014: b9000c1f     	str	wzr, [x0, #0xc]
  4d9018: 910223e0     	add	x0, sp, #0x88
  4d901c: 2a0003e2     	mov	w2, w0
  4d9020: 52800001     	mov	w1, #0x0                // =0
  4d9024: 52800000     	mov	w0, #0x0                // =0
  4d9028: 94114033     	bl	0x9290f4 <Scr_GetVector(int, unsigned int, vec3_t*)>
  4d902c: 9101e3e0     	add	x0, sp, #0x78
  4d9030: 2a0003e2     	mov	w2, w0
  4d9034: 52800021     	mov	w1, #0x1                // =1
  4d9038: 52800000     	mov	w0, #0x0                // =0
  4d903c: 9411402e     	bl	0x9290f4 <Scr_GetVector(int, unsigned int, vec3_t*)>
  4d9040: 52807fe0     	mov	w0, #0x3ff              // =1023
  4d9044: b90063e0     	str	w0, [sp, #0x60]
  4d9048: 52807fe0     	mov	w0, #0x3ff              // =1023
  4d904c: b90067e0     	str	w0, [sp, #0x64]
  4d9050: 910263e0     	add	x0, sp, #0x98
  4d9054: 2a0003e0     	mov	w0, w0
  4d9058: 52807fe1     	mov	w1, #0x3ff              // =1023
  4d905c: b9000001     	str	w1, [x0]
  4d9060: 910263e0     	add	x0, sp, #0x98
  4d9064: b9005fe0     	str	w0, [sp, #0x5c]
  4d9068: b90057ff     	str	wzr, [sp, #0x54]
  4d906c: b9005bff     	str	wzr, [sp, #0x58]
  4d9070: b9006fff     	str	wzr, [sp, #0x6c]
  4d9074: b9006bff     	str	wzr, [sp, #0x68]
  4d9078: b90073ff     	str	wzr, [sp, #0x70]
  4d907c: b90077ff     	str	wzr, [sp, #0x74]
  4d9080: 910263e0     	add	x0, sp, #0x98
  4d9084: 11001000     	add	w0, w0, #0x4
  4d9088: 2a0003e0     	mov	w0, w0
  4d908c: 12800001     	mov	w1, #-0x1               // =-1
  4d9090: b9000001     	str	w1, [x0]
  4d9094: 910263e0     	add	x0, sp, #0x98
  4d9098: 11002000     	add	w0, w0, #0x8
  4d909c: 2a0003e0     	mov	w0, w0
  4d90a0: 52800021     	mov	w1, #0x1                // =1
  4d90a4: 72a02021     	movk	w1, #0x101, lsl #16
  4d90a8: b9000001     	str	w1, [x0]
  4d90ac: 52800220     	mov	w0, #0x11               // =17
  4d90b0: 72a01040     	movk	w0, #0x82, lsl #16
  4d90b4: b90053e0     	str	w0, [sp, #0x50]
  4d90b8: 910143e3     	add	x3, sp, #0x50
  4d90bc: 9101e3e2     	add	x2, sp, #0x78
  4d90c0: 910223e1     	add	x1, sp, #0x88
  4d90c4: 910043e0     	add	x0, sp, #0x10
  4d90c8: 2a0303e5     	mov	w5, w3
  4d90cc: 2a0203e4     	mov	w4, w2
  4d90d0: d000a423     	adrp	x3, 0x195f000 <_GLOBAL_OFFSET_TABLE_+0x8670>
  4d90d4: b9438063     	ldr	w3, [x3, #0x380]
  4d90d8: f000a3e2     	adrp	x2, 0x1958000 <_GLOBAL_OFFSET_TABLE_+0x1670>
  4d90dc: b949b042     	ldr	w2, [x2, #0x9b0]
  4d90e0: 942b2386     	bl	0xfa1ef8 <SV_TraceCapsule(trace_t*, vec3_t*, vec3_t*, vec3_t*, vec3_t*, col_context_t*)>
  4d90e4: bd407bfe     	ldr	s30, [sp, #0x78]
  4d90e8: bd408bff     	ldr	s31, [sp, #0x88]
  4d90ec: 1e3f3bde     	fsub	s30, s30, s31
  4d90f0: b940abe0     	ldr	w0, [sp, #0xa8]
  4d90f4: bd40001f     	ldr	s31, [x0]
  4d90f8: 1e3f0bde     	fmul	s30, s30, s31
  4d90fc: bd408bff     	ldr	s31, [sp, #0x88]
  4d9100: 1e3f2bdf     	fadd	s31, s30, s31
  4d9104: bd009bff     	str	s31, [sp, #0x98]
  4d9108: bd407ffe     	ldr	s30, [sp, #0x7c]
  4d910c: bd408fff     	ldr	s31, [sp, #0x8c]
  4d9110: 1e3f3bde     	fsub	s30, s30, s31
  4d9114: b940abe0     	ldr	w0, [sp, #0xa8]
  4d9118: bd40001f     	ldr	s31, [x0]
  4d911c: 1e3f0bde     	fmul	s30, s30, s31
  4d9120: bd408fff     	ldr	s31, [sp, #0x8c]
  4d9124: 1e3f2bdf     	fadd	s31, s30, s31
  4d9128: bd009fff     	str	s31, [sp, #0x9c]
  4d912c: bd4083fe     	ldr	s30, [sp, #0x80]
  4d9130: bd4093ff     	ldr	s31, [sp, #0x90]
  4d9134: 1e3f3bde     	fsub	s30, s30, s31
  4d9138: b940abe0     	ldr	w0, [sp, #0xa8]
  4d913c: bd40001f     	ldr	s31, [x0]
  4d9140: 1e3f0bde     	fmul	s30, s30, s31
  4d9144: bd4093ff     	ldr	s31, [sp, #0x90]
  4d9148: 1e3f2bdf     	fadd	s31, s30, s31
  4d914c: bd00a3ff     	str	s31, [sp, #0xa0]
  4d9150: 910263e0     	add	x0, sp, #0x98
  4d9154: 2a0003e1     	mov	w1, w0
  4d9158: 52800000     	mov	w0, #0x0                // =0
  4d915c: 941134c2     	bl	0x926464 <Scr_AddVector(int, vec3_t*)>
  4d9160: d503201f     	nop
  4d9164: a8cb7bfd     	ldp	x29, x30, [sp], #0xb0
  4d9168: d65f03c0     	ret
