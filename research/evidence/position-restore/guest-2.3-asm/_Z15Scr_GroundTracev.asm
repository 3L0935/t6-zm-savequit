
/home/elo/.hermes/evidence/t6requiem-2.3-apk/extracted/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

004d3c88 <Scr_GroundTrace()>:
  4d3c88: a9b57bfd     	stp	x29, x30, [sp, #-0xb0]!
  4d3c8c: 910003fd     	mov	x29, sp
  4d3c90: 910043e0     	add	x0, sp, #0x10
  4d3c94: b900a3e0     	str	w0, [sp, #0xa0]
  4d3c98: 910043e0     	add	x0, sp, #0x10
  4d3c9c: 11004000     	add	w0, w0, #0x10
  4d3ca0: b9009fe0     	str	w0, [sp, #0x9c]
  4d3ca4: 910043e0     	add	x0, sp, #0x10
  4d3ca8: 11005000     	add	w0, w0, #0x14
  4d3cac: b9009be0     	str	w0, [sp, #0x98]
  4d3cb0: 910043e0     	add	x0, sp, #0x10
  4d3cb4: 11007000     	add	w0, w0, #0x1c
  4d3cb8: b90097e0     	str	w0, [sp, #0x94]
  4d3cbc: 910043e0     	add	x0, sp, #0x10
  4d3cc0: 11008000     	add	w0, w0, #0x20
  4d3cc4: b90093e0     	str	w0, [sp, #0x90]
  4d3cc8: 52807fe0     	mov	w0, #0x3ff              // =1023
  4d3ccc: b900afe0     	str	w0, [sp, #0xac]
  4d3cd0: 529d9660     	mov	w0, #0xecb3             // =60595
  4d3cd4: 72a05000     	movk	w0, #0x280, lsl #16
  4d3cd8: b900abe0     	str	w0, [sp, #0xa8]
  4d3cdc: b940a3e0     	ldr	w0, [sp, #0xa0]
  4d3ce0: b900001f     	str	wzr, [x0]
  4d3ce4: b940a3e0     	ldr	w0, [sp, #0xa0]
  4d3ce8: b900041f     	str	wzr, [x0, #0x4]
  4d3cec: b940a3e0     	ldr	w0, [sp, #0xa0]
  4d3cf0: b900081f     	str	wzr, [x0, #0x8]
  4d3cf4: b940a3e0     	ldr	w0, [sp, #0xa0]
  4d3cf8: b9000c1f     	str	wzr, [x0, #0xc]
  4d3cfc: 910183e0     	add	x0, sp, #0x60
  4d3d00: 2a0003e2     	mov	w2, w0
  4d3d04: 52800001     	mov	w1, #0x0                // =0
  4d3d08: 52800000     	mov	w0, #0x0                // =0
  4d3d0c: 941154fa     	bl	0x9290f4 <Scr_GetVector(int, unsigned int, vec3_t*)>
  4d3d10: 9101c3e0     	add	x0, sp, #0x70
  4d3d14: 2a0003e2     	mov	w2, w0
  4d3d18: 52800021     	mov	w1, #0x1                // =1
  4d3d1c: 52800000     	mov	w0, #0x0                // =0
  4d3d20: 941154f5     	bl	0x9290f4 <Scr_GetVector(int, unsigned int, vec3_t*)>
  4d3d24: 52800041     	mov	w1, #0x2                // =2
  4d3d28: 52800000     	mov	w0, #0x0                // =0
  4d3d2c: 941152a7     	bl	0x9287c8 <Scr_GetInt(int, unsigned int)>
  4d3d30: b9008fe0     	str	w0, [sp, #0x8c]
  4d3d34: b9408fe0     	ldr	w0, [sp, #0x8c]
  4d3d38: 7100001f     	cmp	w0, #0x0
  4d3d3c: 54000081     	b.ne	0x4d3d4c <Scr_GroundTrace()+0xc4>
  4d3d40: 528d9660     	mov	w0, #0x6cb3             // =27827
  4d3d44: 72a01000     	movk	w0, #0x80, lsl #16
  4d3d48: b900abe0     	str	w0, [sp, #0xa8]
  4d3d4c: b000a460     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  4d3d50: b9406400     	ldr	w0, [x0, #0x64]
  4d3d54: b9401c00     	ldr	w0, [x0, #0x1c]
  4d3d58: 71000c1f     	cmp	w0, #0x3
  4d3d5c: 540001e8     	b.hi	0x4d3d98 <Scr_GroundTrace()+0x110>
  4d3d60: 52800081     	mov	w1, #0x4                // =4
  4d3d64: f0006860     	adrp	x0, 0x11e2000 <NAN+0x420>
  4d3d68: 11228000     	add	w0, w0, #0x8a0
  4d3d6c: 942864c9     	bl	0xeed090 <va(char*, ...)>
  4d3d70: b90087e0     	str	w0, [sp, #0x84]
  4d3d74: b94087e1     	ldr	w1, [sp, #0x84]
  4d3d78: 52800000     	mov	w0, #0x0                // =0
  4d3d7c: 94002169     	bl	0x4dc320 <Scr_SetErrorMessage(int, char*)>
  4d3d80: b000a460     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  4d3d84: b9406400     	ldr	w0, [x0, #0x64]
  4d3d88: 3900581f     	strb	wzr, [x0, #0x16]
  4d3d8c: 52800000     	mov	w0, #0x0                // =0
  4d3d90: 97ffecf0     	bl	0x4cf150 <Scr_ErrorInternal(int)>
  4d3d94: 1400001c     	b	0x4d3e04 <Scr_GroundTrace()+0x17c>
  4d3d98: b000a460     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  4d3d9c: b9406400     	ldr	w0, [x0, #0x64]
  4d3da0: b9401000     	ldr	w0, [x0, #0x10]
  4d3da4: 51006000     	sub	w0, w0, #0x18
  4d3da8: 2a0003e0     	mov	w0, w0
  4d3dac: b9400000     	ldr	w0, [x0]
  4d3db0: 7100041f     	cmp	w0, #0x1
  4d3db4: 54000141     	b.ne	0x4d3ddc <Scr_GroundTrace()+0x154>
  4d3db8: 52800061     	mov	w1, #0x3                // =3
  4d3dbc: 52800000     	mov	w0, #0x0                // =0
  4d3dc0: 9411534a     	bl	0x928ae8 <Scr_GetPointerType(int, unsigned int)>
  4d3dc4: b9008fe0     	str	w0, [sp, #0x8c]
  4d3dc8: b9408fe0     	ldr	w0, [sp, #0x8c]
  4d3dcc: 7100501f     	cmp	w0, #0x14
  4d3dd0: 54000061     	b.ne	0x4d3ddc <Scr_GroundTrace()+0x154>
  4d3dd4: 52800020     	mov	w0, #0x1                // =1
  4d3dd8: 14000002     	b	0x4d3de0 <Scr_GroundTrace()+0x158>
  4d3ddc: 52800000     	mov	w0, #0x0                // =0
  4d3de0: 12000000     	and	w0, w0, #0x1
  4d3de4: 7100001f     	cmp	w0, #0x0
  4d3de8: 540000e0     	b.eq	0x4d3e04 <Scr_GroundTrace()+0x17c>
  4d3dec: 52800060     	mov	w0, #0x3                // =3
  4d3df0: 94169833     	bl	0xa79ebc <Scr_GetEntity(unsigned int)>
  4d3df4: b9008be0     	str	w0, [sp, #0x88]
  4d3df8: b9408be0     	ldr	w0, [sp, #0x88]
  4d3dfc: b9400000     	ldr	w0, [x0]
  4d3e00: b900afe0     	str	w0, [sp, #0xac]
  4d3e04: b000a460     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  4d3e08: b9406400     	ldr	w0, [x0, #0x64]
  4d3e0c: b9401c00     	ldr	w0, [x0, #0x1c]
  4d3e10: 7100141f     	cmp	w0, #0x5
  4d3e14: 54000141     	b.ne	0x4d3e3c <Scr_GroundTrace()+0x1b4>
  4d3e18: 52800081     	mov	w1, #0x4                // =4
  4d3e1c: 52800000     	mov	w0, #0x0                // =0
  4d3e20: 9411526a     	bl	0x9287c8 <Scr_GetInt(int, unsigned int)>
  4d3e24: b9008fe0     	str	w0, [sp, #0x8c]
  4d3e28: b9408fe0     	ldr	w0, [sp, #0x8c]
  4d3e2c: 7100001f     	cmp	w0, #0x0
  4d3e30: 54000060     	b.eq	0x4d3e3c <Scr_GroundTrace()+0x1b4>
  4d3e34: 52800020     	mov	w0, #0x1                // =1
  4d3e38: 14000002     	b	0x4d3e40 <Scr_GroundTrace()+0x1b8>
  4d3e3c: 52800000     	mov	w0, #0x0                // =0
  4d3e40: 12000000     	and	w0, w0, #0x1
  4d3e44: 7100001f     	cmp	w0, #0x0
  4d3e48: 54000080     	b.eq	0x4d3e58 <Scr_GroundTrace()+0x1d0>
  4d3e4c: b940abe0     	ldr	w0, [sp, #0xa8]
  4d3e50: 121a7800     	and	w0, w0, #0xffffffdf
  4d3e54: b900abe0     	str	w0, [sp, #0xa8]
  4d3e58: b000a460     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  4d3e5c: b9406400     	ldr	w0, [x0, #0x64]
  4d3e60: b9401c00     	ldr	w0, [x0, #0x1c]
  4d3e64: 7100181f     	cmp	w0, #0x6
  4d3e68: 54000141     	b.ne	0x4d3e90 <Scr_GroundTrace()+0x208>
  4d3e6c: 528000a1     	mov	w1, #0x5                // =5
  4d3e70: 52800000     	mov	w0, #0x0                // =0
  4d3e74: 94115255     	bl	0x9287c8 <Scr_GetInt(int, unsigned int)>
  4d3e78: b9008fe0     	str	w0, [sp, #0x8c]
  4d3e7c: b9408fe0     	ldr	w0, [sp, #0x8c]
  4d3e80: 7100001f     	cmp	w0, #0x0
  4d3e84: 54000060     	b.eq	0x4d3e90 <Scr_GroundTrace()+0x208>
  4d3e88: 52800020     	mov	w0, #0x1                // =1
  4d3e8c: 14000002     	b	0x4d3e94 <Scr_GroundTrace()+0x20c>
  4d3e90: 52800000     	mov	w0, #0x0                // =0
  4d3e94: 12000000     	and	w0, w0, #0x1
  4d3e98: 7100001f     	cmp	w0, #0x0
  4d3e9c: 54000080     	b.eq	0x4d3eac <Scr_GroundTrace()+0x224>
  4d3ea0: b940abe0     	ldr	w0, [sp, #0xa8]
  4d3ea4: 121b7800     	and	w0, w0, #0xffffffef
  4d3ea8: b900abe0     	str	w0, [sp, #0xa8]
  4d3eac: b940abe0     	ldr	w0, [sp, #0xa8]
  4d3eb0: 9101c3e2     	add	x2, sp, #0x70
  4d3eb4: 910183e1     	add	x1, sp, #0x60
  4d3eb8: 910043e6     	add	x6, sp, #0x10
  4d3ebc: 52800005     	mov	w5, #0x0                // =0
  4d3ec0: 2a0003e4     	mov	w4, w0
  4d3ec4: b940afe3     	ldr	w3, [sp, #0xac]
  4d3ec8: 2a0603e0     	mov	w0, w6
  4d3ecc: 942b2d1e     	bl	0xf9f344 <G_LocationalTrace(trace_t*, vec3_t*, vec3_t*, int, int, unsigned char*)>
  4d3ed0: 52800000     	mov	w0, #0x0                // =0
  4d3ed4: 94115631     	bl	0x929798 <Scr_MakeArray(int)>
  4d3ed8: b9409fe0     	ldr	w0, [sp, #0x9c]
  4d3edc: bd40001f     	ldr	s31, [x0]
  4d3ee0: 1e2043e0     	fmov	s0, s31
  4d3ee4: 52800000     	mov	w0, #0x0                // =0
  4d3ee8: 97f35378     	bl	0x1a8cc8 <void Scr_AddFloat<scriptInstance_t__enumerators, float>(scriptInstance_t__enumerators, float)>
  4d3eec: 9000a460     	adrp	x0, 0x195f000 <_GLOBAL_OFFSET_TABLE_+0x8670>
  4d3ef0: b94a6800     	ldr	w0, [x0, #0xa68]
  4d3ef4: 7940d400     	ldrh	w0, [x0, #0x6a]
  4d3ef8: 2a0003e1     	mov	w1, w0
  4d3efc: 52800000     	mov	w0, #0x0                // =0
  4d3f00: 941143bd     	bl	0x924df4 <Scr_AddArrayStringIndexed(int, unsigned int)>
  4d3f04: bd4073fe     	ldr	s30, [sp, #0x70]
  4d3f08: bd4063ff     	ldr	s31, [sp, #0x60]
  4d3f0c: 1e3f3bdf     	fsub	s31, s30, s31
  4d3f10: bd00a7ff     	str	s31, [sp, #0xa4]
  4d3f14: b9409fe0     	ldr	w0, [sp, #0x9c]
  4d3f18: bd40001e     	ldr	s30, [x0]
  4d3f1c: bd40a7ff     	ldr	s31, [sp, #0xa4]
  4d3f20: 1e3f0bde     	fmul	s30, s30, s31
  4d3f24: bd4063ff     	ldr	s31, [sp, #0x60]
  4d3f28: 1e3f2bdf     	fadd	s31, s30, s31
  4d3f2c: bd0053ff     	str	s31, [sp, #0x50]
  4d3f30: bd4077fe     	ldr	s30, [sp, #0x74]
  4d3f34: bd4067ff     	ldr	s31, [sp, #0x64]
  4d3f38: 1e3f3bdf     	fsub	s31, s30, s31
  4d3f3c: bd0083ff     	str	s31, [sp, #0x80]
  4d3f40: b9409fe0     	ldr	w0, [sp, #0x9c]
  4d3f44: bd40001e     	ldr	s30, [x0]
  4d3f48: bd4083ff     	ldr	s31, [sp, #0x80]
  4d3f4c: 1e3f0bde     	fmul	s30, s30, s31
  4d3f50: bd4067ff     	ldr	s31, [sp, #0x64]
  4d3f54: 1e3f2bdf     	fadd	s31, s30, s31
  4d3f58: bd0057ff     	str	s31, [sp, #0x54]
  4d3f5c: bd407bfe     	ldr	s30, [sp, #0x78]
  4d3f60: bd406bff     	ldr	s31, [sp, #0x68]
  4d3f64: 1e3f3bdf     	fsub	s31, s30, s31
  4d3f68: bd007fff     	str	s31, [sp, #0x7c]
  4d3f6c: b9409fe0     	ldr	w0, [sp, #0x9c]
  4d3f70: bd40001e     	ldr	s30, [x0]
  4d3f74: bd407fff     	ldr	s31, [sp, #0x7c]
  4d3f78: 1e3f0bde     	fmul	s30, s30, s31
  4d3f7c: bd406bff     	ldr	s31, [sp, #0x68]
  4d3f80: 1e3f2bdf     	fadd	s31, s30, s31
  4d3f84: bd005bff     	str	s31, [sp, #0x58]
  4d3f88: 910143e0     	add	x0, sp, #0x50
  4d3f8c: 2a0003e1     	mov	w1, w0
  4d3f90: 52800000     	mov	w0, #0x0                // =0
  4d3f94: 94114934     	bl	0x926464 <Scr_AddVector(int, vec3_t*)>
  4d3f98: 9000a460     	adrp	x0, 0x195f000 <_GLOBAL_OFFSET_TABLE_+0x8670>
  4d3f9c: b94a6800     	ldr	w0, [x0, #0xa68]
  4d3fa0: 79417400     	ldrh	w0, [x0, #0xba]
  4d3fa4: 2a0003e1     	mov	w1, w0
  4d3fa8: 52800000     	mov	w0, #0x0                // =0
  4d3fac: 94114392     	bl	0x924df4 <Scr_AddArrayStringIndexed(int, unsigned int)>
  4d3fb0: b94097e0     	ldr	w0, [sp, #0x94]
  4d3fb4: b9400000     	ldr	w0, [x0]
  4d3fb8: 7100081f     	cmp	w0, #0x2
  4d3fbc: 540002a0     	b.eq	0x4d4010 <Scr_GroundTrace()+0x388>
  4d3fc0: b94097e0     	ldr	w0, [sp, #0x94]
  4d3fc4: b9400000     	ldr	w0, [x0]
  4d3fc8: 71000c1f     	cmp	w0, #0x3
  4d3fcc: 54000220     	b.eq	0x4d4010 <Scr_GroundTrace()+0x388>
  4d3fd0: b94097e0     	ldr	w0, [sp, #0x94]
  4d3fd4: b9400000     	ldr	w0, [x0]
  4d3fd8: 7100101f     	cmp	w0, #0x4
  4d3fdc: 540001a0     	b.eq	0x4d4010 <Scr_GroundTrace()+0x388>
  4d3fe0: b94097e0     	ldr	w0, [sp, #0x94]
  4d3fe4: b9400000     	ldr	w0, [x0]
  4d3fe8: 7100041f     	cmp	w0, #0x1
  4d3fec: 54000121     	b.ne	0x4d4010 <Scr_GroundTrace()+0x388>
  4d3ff0: b94093e0     	ldr	w0, [sp, #0x90]
  4d3ff4: 79400000     	ldrh	w0, [x0]
  4d3ff8: 710ffc1f     	cmp	w0, #0x3ff
  4d3ffc: 540000a0     	b.eq	0x4d4010 <Scr_GroundTrace()+0x388>
  4d4000: b94093e0     	ldr	w0, [sp, #0x90]
  4d4004: 79400000     	ldrh	w0, [x0]
  4d4008: 710ff81f     	cmp	w0, #0x3fe
  4d400c: 54000081     	b.ne	0x4d401c <Scr_GroundTrace()+0x394>
  4d4010: 52800000     	mov	w0, #0x0                // =0
  4d4014: 9411480e     	bl	0x92604c <Scr_AddUndefined(int)>
  4d4018: 14000015     	b	0x4d406c <Scr_GroundTrace()+0x3e4>
  4d401c: b94093e0     	ldr	w0, [sp, #0x90]
  4d4020: 79400000     	ldrh	w0, [x0]
  4d4024: 2a0003e2     	mov	w2, w0
  4d4028: b000a441     	adrp	x1, 0x195d000 <_GLOBAL_OFFSET_TABLE_+0x6670>
  4d402c: b94c1c21     	ldr	w1, [x1, #0xc1c]
  4d4030: 52806380     	mov	w0, #0x31c              // =796
  4d4034: 1b007c40     	mul	w0, w2, w0
  4d4038: 93407c00     	sxtw	x0, w0
  4d403c: b8606821     	ldr	w1, [x1, x0]
  4d4040: b000a440     	adrp	x0, 0x195d000 <_GLOBAL_OFFSET_TABLE_+0x6670>
  4d4044: b94fd400     	ldr	w0, [x0, #0xfd4]
  4d4048: b9400000     	ldr	w0, [x0]
  4d404c: 2a0003e3     	mov	w3, w0
  4d4050: 52800002     	mov	w2, #0x0                // =0
  4d4054: 52800000     	mov	w0, #0x0                // =0
  4d4058: 97f32816     	bl	0x19e0b0 <unsigned int Scr_GetEntityId<scriptInstance_t__enumerators, int, int, unsigned int>(scriptInstance_t__enumerators, int, int, unsigned int)>
  4d405c: b900abe0     	str	w0, [sp, #0xa8]
  4d4060: b940abe1     	ldr	w1, [sp, #0xa8]
  4d4064: 52800000     	mov	w0, #0x0                // =0
  4d4068: 94114666     	bl	0x925a00 <Scr_AddObject(int, unsigned int)>
  4d406c: f000a440     	adrp	x0, 0x195f000 <_GLOBAL_OFFSET_TABLE_+0x8670>
  4d4070: b94a6800     	ldr	w0, [x0, #0xa68]
  4d4074: 7940b400     	ldrh	w0, [x0, #0x5a]
  4d4078: 2a0003e1     	mov	w1, w0
  4d407c: 52800000     	mov	w0, #0x0                // =0
  4d4080: 9411435d     	bl	0x924df4 <Scr_AddArrayStringIndexed(int, unsigned int)>
  4d4084: b9409fe0     	ldr	w0, [sp, #0x9c]
  4d4088: bd40001e     	ldr	s30, [x0]
  4d408c: d000a440     	adrp	x0, 0x195e000 <_GLOBAL_OFFSET_TABLE_+0x7670>
  4d4090: b94c8c00     	ldr	w0, [x0, #0xc8c]
  4d4094: bd40001f     	ldr	s31, [x0]
  4d4098: 1e3f23d0     	fcmpe	s30, s31
  4d409c: 5400004a     	b.ge	0x4d40a4 <Scr_GroundTrace()+0x41c>
  4d40a0: 1400003d     	b	0x4d4194 <Scr_GroundTrace()+0x50c>
  4d40a4: bd40a7ff     	ldr	s31, [sp, #0xa4]
  4d40a8: bd0073ff     	str	s31, [sp, #0x70]
  4d40ac: bd4083ff     	ldr	s31, [sp, #0x80]
  4d40b0: bd0077ff     	str	s31, [sp, #0x74]
  4d40b4: bd407fff     	ldr	s31, [sp, #0x7c]
  4d40b8: bd007bff     	str	s31, [sp, #0x78]
  4d40bc: bd4083ff     	ldr	s31, [sp, #0x80]
  4d40c0: 1e3f0bfe     	fmul	s30, s31, s31
  4d40c4: bd40a7ff     	ldr	s31, [sp, #0xa4]
  4d40c8: 1e3f0bff     	fmul	s31, s31, s31
  4d40cc: 1e3f2bde     	fadd	s30, s30, s31
  4d40d0: bd407fff     	ldr	s31, [sp, #0x7c]
  4d40d4: 1e3f0bff     	fmul	s31, s31, s31
  4d40d8: 1e3f2bdf     	fadd	s31, s30, s31
  4d40dc: 1e2043e0     	fmov	s0, s31
  4d40e0: 97f44fe6     	bl	0x1e8078 <sqrtf(float)>
  4d40e4: bd00a7e0     	str	s0, [sp, #0xa4]
  4d40e8: bd40a7ff     	ldr	s31, [sp, #0xa4]
  4d40ec: 1e2023f8     	fcmpe	s31, #0.0
  4d40f0: 54000049     	b.ls	0x4d40f8 <Scr_GroundTrace()+0x470>
  4d40f4: 14000005     	b	0x4d4108 <Scr_GroundTrace()+0x480>
  4d40f8: d000a440     	adrp	x0, 0x195e000 <_GLOBAL_OFFSET_TABLE_+0x7670>
  4d40fc: b94c8c00     	ldr	w0, [x0, #0xc8c]
  4d4100: bd40001f     	ldr	s31, [x0]
  4d4104: bd00a7ff     	str	s31, [sp, #0xa4]
  4d4108: d000a440     	adrp	x0, 0x195e000 <_GLOBAL_OFFSET_TABLE_+0x7670>
  4d410c: b94c8c00     	ldr	w0, [x0, #0xc8c]
  4d4110: bd40001e     	ldr	s30, [x0]
  4d4114: bd40a7ff     	ldr	s31, [sp, #0xa4]
  4d4118: 1e3f1bdf     	fdiv	s31, s30, s31
  4d411c: bd00a7ff     	str	s31, [sp, #0xa4]
  4d4120: bd4073fe     	ldr	s30, [sp, #0x70]
  4d4124: bd40a7ff     	ldr	s31, [sp, #0xa4]
  4d4128: 1e3f0bdf     	fmul	s31, s30, s31
  4d412c: bd0073ff     	str	s31, [sp, #0x70]
  4d4130: bd4077fe     	ldr	s30, [sp, #0x74]
  4d4134: bd40a7ff     	ldr	s31, [sp, #0xa4]
  4d4138: 1e3f0bdf     	fmul	s31, s30, s31
  4d413c: bd0077ff     	str	s31, [sp, #0x74]
  4d4140: bd407bfe     	ldr	s30, [sp, #0x78]
  4d4144: bd40a7ff     	ldr	s31, [sp, #0xa4]
  4d4148: 1e3f0bdf     	fmul	s31, s30, s31
  4d414c: bd007bff     	str	s31, [sp, #0x78]
  4d4150: 9101c3e0     	add	x0, sp, #0x70
  4d4154: 2a0003e1     	mov	w1, w0
  4d4158: 52800000     	mov	w0, #0x0                // =0
  4d415c: 941148c2     	bl	0x926464 <Scr_AddVector(int, vec3_t*)>
  4d4160: f000a440     	adrp	x0, 0x195f000 <_GLOBAL_OFFSET_TABLE_+0x8670>
  4d4164: b94a6800     	ldr	w0, [x0, #0xa68]
  4d4168: 79416000     	ldrh	w0, [x0, #0xb0]
  4d416c: 2a0003e1     	mov	w1, w0
  4d4170: 52800000     	mov	w0, #0x0                // =0
  4d4174: 94114320     	bl	0x924df4 <Scr_AddArrayStringIndexed(int, unsigned int)>
  4d4178: f000a440     	adrp	x0, 0x195f000 <_GLOBAL_OFFSET_TABLE_+0x8670>
  4d417c: b94a6800     	ldr	w0, [x0, #0xa68]
  4d4180: 79415c00     	ldrh	w0, [x0, #0xae]
  4d4184: 2a0003e1     	mov	w1, w0
  4d4188: 52800000     	mov	w0, #0x0                // =0
  4d418c: 941143a6     	bl	0x925024 <Scr_AddConstString(int, unsigned int)>
  4d4190: 14000026     	b	0x4d4228 <Scr_GroundTrace()+0x5a0>
  4d4194: b940a3e1     	ldr	w1, [sp, #0xa0]
  4d4198: 52800000     	mov	w0, #0x0                // =0
  4d419c: 941148b2     	bl	0x926464 <Scr_AddVector(int, vec3_t*)>
  4d41a0: f000a440     	adrp	x0, 0x195f000 <_GLOBAL_OFFSET_TABLE_+0x8670>
  4d41a4: b94a6800     	ldr	w0, [x0, #0xa68]
  4d41a8: 79416000     	ldrh	w0, [x0, #0xb0]
  4d41ac: 2a0003e1     	mov	w1, w0
  4d41b0: 52800000     	mov	w0, #0x0                // =0
  4d41b4: 94114310     	bl	0x924df4 <Scr_AddArrayStringIndexed(int, unsigned int)>
  4d41b8: b9409be0     	ldr	w0, [sp, #0x98]
  4d41bc: b9400000     	ldr	w0, [x0]
  4d41c0: 13147c00     	asr	w0, w0, #20
  4d41c4: 12001400     	and	w0, w0, #0x3f
  4d41c8: b900abe0     	str	w0, [sp, #0xa8]
  4d41cc: b940abe0     	ldr	w0, [sp, #0xa8]
  4d41d0: 51000400     	sub	w0, w0, #0x1
  4d41d4: 7100781f     	cmp	w0, #0x1e
  4d41d8: 54000208     	b.hi	0x4d4218 <Scr_GroundTrace()+0x590>
  4d41dc: 9000a460     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  4d41e0: b94be400     	ldr	w0, [x0, #0xbe4]
  4d41e4: 2a0003e2     	mov	w2, w0
  4d41e8: b940abe0     	ldr	w0, [sp, #0xa8]
  4d41ec: 51000401     	sub	w1, w0, #0x1
  4d41f0: 2a0103e0     	mov	w0, w1
  4d41f4: 531e7400     	lsl	w0, w0, #2
  4d41f8: 0b010000     	add	w0, w0, w1
  4d41fc: 531e7400     	lsl	w0, w0, #2
  4d4200: 93407c00     	sxtw	x0, w0
  4d4204: b8606840     	ldr	w0, [x2, x0]
  4d4208: 2a0003e1     	mov	w1, w0
  4d420c: 52800000     	mov	w0, #0x0                // =0
  4d4210: 9411467b     	bl	0x925bfc <Scr_AddString(int, char*)>
  4d4214: 14000005     	b	0x4d4228 <Scr_GroundTrace()+0x5a0>
  4d4218: d0006860     	adrp	x0, 0x11e2000 <NAN+0x420>
  4d421c: 112ce001     	add	w1, w0, #0xb38
  4d4220: 52800000     	mov	w0, #0x0                // =0
  4d4224: 94114676     	bl	0x925bfc <Scr_AddString(int, char*)>
  4d4228: f000a440     	adrp	x0, 0x195f000 <_GLOBAL_OFFSET_TABLE_+0x8670>
  4d422c: b94a6800     	ldr	w0, [x0, #0xa68]
  4d4230: 7941cc00     	ldrh	w0, [x0, #0xe6]
  4d4234: 2a0003e1     	mov	w1, w0
  4d4238: 52800000     	mov	w0, #0x0                // =0
  4d423c: 941142ee     	bl	0x924df4 <Scr_AddArrayStringIndexed(int, unsigned int)>
  4d4240: d503201f     	nop
  4d4244: a8cb7bfd     	ldp	x29, x30, [sp], #0xb0
  4d4248: d65f03c0     	ret
