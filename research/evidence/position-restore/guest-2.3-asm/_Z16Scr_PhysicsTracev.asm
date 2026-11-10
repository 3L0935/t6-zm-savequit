
/home/elo/.hermes/evidence/t6requiem-2.3-apk/extracted/assets/guest/t6zm_guest.elf:	file format elf32-unknown

Disassembly of section .text:

004d82cc <Scr_PhysicsTrace()>:
  4d82cc: a9b07bfd     	stp	x29, x30, [sp, #-0x100]!
  4d82d0: 910003fd     	mov	x29, sp
  4d82d4: 910043e0     	add	x0, sp, #0x10
  4d82d8: b900efe0     	str	w0, [sp, #0xec]
  4d82dc: 910043e0     	add	x0, sp, #0x10
  4d82e0: 11004000     	add	w0, w0, #0x10
  4d82e4: b900ebe0     	str	w0, [sp, #0xe8]
  4d82e8: 910043e0     	add	x0, sp, #0x10
  4d82ec: 11005000     	add	w0, w0, #0x14
  4d82f0: b900e7e0     	str	w0, [sp, #0xe4]
  4d82f4: 910043e0     	add	x0, sp, #0x10
  4d82f8: 11007000     	add	w0, w0, #0x1c
  4d82fc: b900e3e0     	str	w0, [sp, #0xe0]
  4d8300: 910043e0     	add	x0, sp, #0x10
  4d8304: 11008000     	add	w0, w0, #0x20
  4d8308: b900dfe0     	str	w0, [sp, #0xdc]
  4d830c: b940efe0     	ldr	w0, [sp, #0xec]
  4d8310: b900001f     	str	wzr, [x0]
  4d8314: b940efe0     	ldr	w0, [sp, #0xec]
  4d8318: b900041f     	str	wzr, [x0, #0x4]
  4d831c: b940efe0     	ldr	w0, [sp, #0xec]
  4d8320: b900081f     	str	wzr, [x0, #0x8]
  4d8324: b940efe0     	ldr	w0, [sp, #0xec]
  4d8328: b9000c1f     	str	wzr, [x0, #0xc]
  4d832c: 52800020     	mov	w0, #0x1                // =1
  4d8330: b900fbe0     	str	w0, [sp, #0xf8]
  4d8334: 52807fe0     	mov	w0, #0x3ff              // =1023
  4d8338: b900f3e0     	str	w0, [sp, #0xf0]
  4d833c: 910223e0     	add	x0, sp, #0x88
  4d8340: 2a0003e2     	mov	w2, w0
  4d8344: 52800001     	mov	w1, #0x0                // =0
  4d8348: 52800000     	mov	w0, #0x0                // =0
  4d834c: 9411436a     	bl	0x9290f4 <Scr_GetVector(int, unsigned int, vec3_t*)>
  4d8350: 910263e0     	add	x0, sp, #0x98
  4d8354: 2a0003e2     	mov	w2, w0
  4d8358: 52800021     	mov	w1, #0x1                // =1
  4d835c: 52800000     	mov	w0, #0x0                // =0
  4d8360: 94114365     	bl	0x9290f4 <Scr_GetVector(int, unsigned int, vec3_t*)>
  4d8364: b9007bff     	str	wzr, [sp, #0x78]
  4d8368: b9007fff     	str	wzr, [sp, #0x7c]
  4d836c: b90083ff     	str	wzr, [sp, #0x80]
  4d8370: b900abff     	str	wzr, [sp, #0xa8]
  4d8374: b900afff     	str	wzr, [sp, #0xac]
  4d8378: b900b3ff     	str	wzr, [sp, #0xb0]
  4d837c: 9000a440     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  4d8380: b9406400     	ldr	w0, [x0, #0x64]
  4d8384: b9401c00     	ldr	w0, [x0, #0x1c]
  4d8388: 7100181f     	cmp	w0, #0x6
  4d838c: 54000200     	b.eq	0x4d83cc <Scr_PhysicsTrace()+0x100>
  4d8390: 7100181f     	cmp	w0, #0x6
  4d8394: 54000808     	b.hi	0x4d8494 <Scr_PhysicsTrace()+0x1c8>
  4d8398: 7100141f     	cmp	w0, #0x5
  4d839c: 54000200     	b.eq	0x4d83dc <Scr_PhysicsTrace()+0x110>
  4d83a0: 7100141f     	cmp	w0, #0x5
  4d83a4: 54000788     	b.hi	0x4d8494 <Scr_PhysicsTrace()+0x1c8>
  4d83a8: 7100101f     	cmp	w0, #0x4
  4d83ac: 540004c0     	b.eq	0x4d8444 <Scr_PhysicsTrace()+0x178>
  4d83b0: 7100101f     	cmp	w0, #0x4
  4d83b4: 54000708     	b.hi	0x4d8494 <Scr_PhysicsTrace()+0x1c8>
  4d83b8: 7100081f     	cmp	w0, #0x2
  4d83bc: 54000580     	b.eq	0x4d846c <Scr_PhysicsTrace()+0x1a0>
  4d83c0: 71000c1f     	cmp	w0, #0x3
  4d83c4: 540004a0     	b.eq	0x4d8458 <Scr_PhysicsTrace()+0x18c>
  4d83c8: 14000033     	b	0x4d8494 <Scr_PhysicsTrace()+0x1c8>
  4d83cc: 528000a1     	mov	w1, #0x5                // =5
  4d83d0: 52800000     	mov	w0, #0x0                // =0
  4d83d4: 941140fd     	bl	0x9287c8 <Scr_GetInt(int, unsigned int)>
  4d83d8: b900fbe0     	str	w0, [sp, #0xf8]
  4d83dc: 52800081     	mov	w1, #0x4                // =4
  4d83e0: 52800000     	mov	w0, #0x0                // =0
  4d83e4: 941142cb     	bl	0x928f10 <Scr_GetType(int, unsigned int)>
  4d83e8: b900dbe0     	str	w0, [sp, #0xd8]
  4d83ec: b940dbe0     	ldr	w0, [sp, #0xd8]
  4d83f0: 7100041f     	cmp	w0, #0x1
  4d83f4: 54000141     	b.ne	0x4d841c <Scr_PhysicsTrace()+0x150>
  4d83f8: 52800081     	mov	w1, #0x4                // =4
  4d83fc: 52800000     	mov	w0, #0x0                // =0
  4d8400: 941141ba     	bl	0x928ae8 <Scr_GetPointerType(int, unsigned int)>
  4d8404: b900dbe0     	str	w0, [sp, #0xd8]
  4d8408: b940dbe0     	ldr	w0, [sp, #0xd8]
  4d840c: 7100501f     	cmp	w0, #0x14
  4d8410: 54000061     	b.ne	0x4d841c <Scr_PhysicsTrace()+0x150>
  4d8414: 52800020     	mov	w0, #0x1                // =1
  4d8418: 14000002     	b	0x4d8420 <Scr_PhysicsTrace()+0x154>
  4d841c: 52800000     	mov	w0, #0x0                // =0
  4d8420: 12000000     	and	w0, w0, #0x1
  4d8424: 7100001f     	cmp	w0, #0x0
  4d8428: 540000e0     	b.eq	0x4d8444 <Scr_PhysicsTrace()+0x178>
  4d842c: 52800080     	mov	w0, #0x4                // =4
  4d8430: 941686a3     	bl	0xa79ebc <Scr_GetEntity(unsigned int)>
  4d8434: b900d7e0     	str	w0, [sp, #0xd4]
  4d8438: b940d7e0     	ldr	w0, [sp, #0xd4]
  4d843c: b9400000     	ldr	w0, [x0]
  4d8440: b900f3e0     	str	w0, [sp, #0xf0]
  4d8444: 9102a3e0     	add	x0, sp, #0xa8
  4d8448: 2a0003e2     	mov	w2, w0
  4d844c: 52800061     	mov	w1, #0x3                // =3
  4d8450: 52800000     	mov	w0, #0x0                // =0
  4d8454: 94114328     	bl	0x9290f4 <Scr_GetVector(int, unsigned int, vec3_t*)>
  4d8458: 9101e3e0     	add	x0, sp, #0x78
  4d845c: 2a0003e2     	mov	w2, w0
  4d8460: 52800041     	mov	w1, #0x2                // =2
  4d8464: 52800000     	mov	w0, #0x0                // =0
  4d8468: 94114323     	bl	0x9290f4 <Scr_GetVector(int, unsigned int, vec3_t*)>
  4d846c: 910223e0     	add	x0, sp, #0x88
  4d8470: 2a0003e2     	mov	w2, w0
  4d8474: 52800001     	mov	w1, #0x0                // =0
  4d8478: 52800000     	mov	w0, #0x0                // =0
  4d847c: 9411431e     	bl	0x9290f4 <Scr_GetVector(int, unsigned int, vec3_t*)>
  4d8480: 910263e0     	add	x0, sp, #0x98
  4d8484: 2a0003e2     	mov	w2, w0
  4d8488: 52800021     	mov	w1, #0x1                // =1
  4d848c: 52800000     	mov	w0, #0x0                // =0
  4d8490: 94114319     	bl	0x9290f4 <Scr_GetVector(int, unsigned int, vec3_t*)>
  4d8494: b90053ff     	str	wzr, [sp, #0x50]
  4d8498: b940fbe0     	ldr	w0, [sp, #0xf8]
  4d849c: 12000000     	and	w0, w0, #0x1
  4d84a0: 7100001f     	cmp	w0, #0x0
  4d84a4: 54000080     	b.eq	0x4d84b4 <Scr_PhysicsTrace()+0x1e8>
  4d84a8: 529d9260     	mov	w0, #0xec93             // =60563
  4d84ac: 72a05000     	movk	w0, #0x280, lsl #16
  4d84b0: b90053e0     	str	w0, [sp, #0x50]
  4d84b4: b940fbe0     	ldr	w0, [sp, #0xf8]
  4d84b8: 121f0000     	and	w0, w0, #0x2
  4d84bc: 7100001f     	cmp	w0, #0x0
  4d84c0: 540000a0     	b.eq	0x4d84d4 <Scr_PhysicsTrace()+0x208>
  4d84c4: b94053e1     	ldr	w1, [sp, #0x50]
  4d84c8: 52804220     	mov	w0, #0x211              // =529
  4d84cc: 2a000020     	orr	w0, w1, w0
  4d84d0: b90053e0     	str	w0, [sp, #0x50]
  4d84d4: b940fbe0     	ldr	w0, [sp, #0xf8]
  4d84d8: 121e0000     	and	w0, w0, #0x4
  4d84dc: 7100001f     	cmp	w0, #0x0
  4d84e0: 54000080     	b.eq	0x4d84f0 <Scr_PhysicsTrace()+0x224>
  4d84e4: b94053e0     	ldr	w0, [sp, #0x50]
  4d84e8: 321b0000     	orr	w0, w0, #0x20
  4d84ec: b90053e0     	str	w0, [sp, #0x50]
  4d84f0: b940fbe0     	ldr	w0, [sp, #0xf8]
  4d84f4: 121d0000     	and	w0, w0, #0x8
  4d84f8: 7100001f     	cmp	w0, #0x0
  4d84fc: 540000c0     	b.eq	0x4d8514 <Scr_PhysicsTrace()+0x248>
  4d8500: b94053e1     	ldr	w1, [sp, #0x50]
  4d8504: 528ed800     	mov	w0, #0x76c0             // =30400
  4d8508: 72a00060     	movk	w0, #0x3, lsl #16
  4d850c: 2a000020     	orr	w0, w1, w0
  4d8510: b90053e0     	str	w0, [sp, #0x50]
  4d8514: b940fbe0     	ldr	w0, [sp, #0xf8]
  4d8518: 7100401f     	cmp	w0, #0x10
  4d851c: 54000061     	b.ne	0x4d8528 <Scr_PhysicsTrace()+0x25c>
  4d8520: 52804000     	mov	w0, #0x200              // =512
  4d8524: b90053e0     	str	w0, [sp, #0x50]
  4d8528: b90057ff     	str	wzr, [sp, #0x54]
  4d852c: b9005bff     	str	wzr, [sp, #0x58]
  4d8530: 52807fe0     	mov	w0, #0x3ff              // =1023
  4d8534: b90063e0     	str	w0, [sp, #0x60]
  4d8538: 52807fe0     	mov	w0, #0x3ff              // =1023
  4d853c: b90067e0     	str	w0, [sp, #0x64]
  4d8540: b9006fff     	str	wzr, [sp, #0x6c]
  4d8544: b9006bff     	str	wzr, [sp, #0x68]
  4d8548: b90073ff     	str	wzr, [sp, #0x70]
  4d854c: b90077ff     	str	wzr, [sp, #0x74]
  4d8550: b940f3e0     	ldr	w0, [sp, #0xf0]
  4d8554: 710ffc1f     	cmp	w0, #0x3ff
  4d8558: 540002c0     	b.eq	0x4d85b0 <Scr_PhysicsTrace()+0x2e4>
  4d855c: f000a3e0     	adrp	x0, 0x1957000 <_GLOBAL_OFFSET_TABLE_+0x670>
  4d8560: b94f7400     	ldr	w0, [x0, #0xf74]
  4d8564: 91402000     	add	x0, x0, #0x8, lsl #12   // =0x8000
  4d8568: b95e1000     	ldr	w0, [x0, #0x1e10]
  4d856c: 1106d000     	add	w0, w0, #0x1b4
  4d8570: 2a0003e0     	mov	w0, w0
  4d8574: 2a0003e2     	mov	w2, w0
  4d8578: f000a3e0     	adrp	x0, 0x1957000 <_GLOBAL_OFFSET_TABLE_+0x670>
  4d857c: b94f7400     	ldr	w0, [x0, #0xf74]
  4d8580: 91402000     	add	x0, x0, #0x8, lsl #12   // =0x8000
  4d8584: b95e1401     	ldr	w1, [x0, #0x1e14]
  4d8588: b940f3e0     	ldr	w0, [sp, #0xf0]
  4d858c: 1b007c20     	mul	w0, w1, w0
  4d8590: 0b000040     	add	w0, w2, w0
  4d8594: 5101a000     	sub	w0, w0, #0x68
  4d8598: 2a0003e0     	mov	w0, w0
  4d859c: 79400000     	ldrh	w0, [x0]
  4d85a0: 7901ffe0     	strh	w0, [sp, #0xfe]
  4d85a4: 7941ffe0     	ldrh	w0, [sp, #0xfe]
  4d85a8: 7100001f     	cmp	w0, #0x0
  4d85ac: 54000061     	b.ne	0x4d85b8 <Scr_PhysicsTrace()+0x2ec>
  4d85b0: 52800020     	mov	w0, #0x1                // =1
  4d85b4: 14000002     	b	0x4d85bc <Scr_PhysicsTrace()+0x2f0>
  4d85b8: 52800000     	mov	w0, #0x0                // =0
  4d85bc: 12000000     	and	w0, w0, #0x1
  4d85c0: 7100001f     	cmp	w0, #0x0
  4d85c4: 540000e0     	b.eq	0x4d85e0 <Scr_PhysicsTrace()+0x314>
  4d85c8: 9102e3e0     	add	x0, sp, #0xb8
  4d85cc: 11001000     	add	w0, w0, #0x4
  4d85d0: 2a0003e0     	mov	w0, w0
  4d85d4: 12800001     	mov	w1, #-0x1               // =-1
  4d85d8: b9000001     	str	w1, [x0]
  4d85dc: 14000007     	b	0x4d85f8 <Scr_PhysicsTrace()+0x32c>
  4d85e0: 7941ffe1     	ldrh	w1, [sp, #0xfe]
  4d85e4: 9102e3e0     	add	x0, sp, #0xb8
  4d85e8: 11001000     	add	w0, w0, #0x4
  4d85ec: 2a0003e0     	mov	w0, w0
  4d85f0: 51000421     	sub	w1, w1, #0x1
  4d85f4: b9000001     	str	w1, [x0]
  4d85f8: 9102e3e0     	add	x0, sp, #0xb8
  4d85fc: b9005fe0     	str	w0, [sp, #0x5c]
  4d8600: 9102e3e0     	add	x0, sp, #0xb8
  4d8604: 11002000     	add	w0, w0, #0x8
  4d8608: 2a0003e0     	mov	w0, w0
  4d860c: 52800021     	mov	w1, #0x1                // =1
  4d8610: 72a02021     	movk	w1, #0x101, lsl #16
  4d8614: b9000001     	str	w1, [x0]
  4d8618: 9102e3e0     	add	x0, sp, #0xb8
  4d861c: 2a0003e0     	mov	w0, w0
  4d8620: b940f3e1     	ldr	w1, [sp, #0xf0]
  4d8624: b9000001     	str	w1, [x0]
  4d8628: 910143e5     	add	x5, sp, #0x50
  4d862c: 910263e4     	add	x4, sp, #0x98
  4d8630: 9102a3e3     	add	x3, sp, #0xa8
  4d8634: 9101e3e2     	add	x2, sp, #0x78
  4d8638: 910223e1     	add	x1, sp, #0x88
  4d863c: 910043e0     	add	x0, sp, #0x10
  4d8640: 942b262e     	bl	0xfa1ef8 <SV_TraceCapsule(trace_t*, vec3_t*, vec3_t*, vec3_t*, vec3_t*, col_context_t*)>
  4d8644: bd409bfe     	ldr	s30, [sp, #0x98]
  4d8648: bd408bff     	ldr	s31, [sp, #0x88]
  4d864c: 1e3f3bdf     	fsub	s31, s30, s31
  4d8650: bd00d3ff     	str	s31, [sp, #0xd0]
  4d8654: b940ebe0     	ldr	w0, [sp, #0xe8]
  4d8658: bd40001e     	ldr	s30, [x0]
  4d865c: bd40d3ff     	ldr	s31, [sp, #0xd0]
  4d8660: 1e3f0bde     	fmul	s30, s30, s31
  4d8664: bd408bff     	ldr	s31, [sp, #0x88]
  4d8668: 1e3f2bdf     	fadd	s31, s30, s31
  4d866c: bd00abff     	str	s31, [sp, #0xa8]
  4d8670: bd409ffe     	ldr	s30, [sp, #0x9c]
  4d8674: bd408fff     	ldr	s31, [sp, #0x8c]
  4d8678: 1e3f3bdf     	fsub	s31, s30, s31
  4d867c: bd00cfff     	str	s31, [sp, #0xcc]
  4d8680: b940ebe0     	ldr	w0, [sp, #0xe8]
  4d8684: bd40001e     	ldr	s30, [x0]
  4d8688: bd40cfff     	ldr	s31, [sp, #0xcc]
  4d868c: 1e3f0bde     	fmul	s30, s30, s31
  4d8690: bd408fff     	ldr	s31, [sp, #0x8c]
  4d8694: 1e3f2bdf     	fadd	s31, s30, s31
  4d8698: bd00afff     	str	s31, [sp, #0xac]
  4d869c: bd40a3fe     	ldr	s30, [sp, #0xa0]
  4d86a0: bd4093ff     	ldr	s31, [sp, #0x90]
  4d86a4: 1e3f3bdf     	fsub	s31, s30, s31
  4d86a8: bd00cbff     	str	s31, [sp, #0xc8]
  4d86ac: b940ebe0     	ldr	w0, [sp, #0xe8]
  4d86b0: bd40001e     	ldr	s30, [x0]
  4d86b4: bd40cbff     	ldr	s31, [sp, #0xc8]
  4d86b8: 1e3f0bde     	fmul	s30, s30, s31
  4d86bc: bd4093ff     	ldr	s31, [sp, #0x90]
  4d86c0: 1e3f2bdf     	fadd	s31, s30, s31
  4d86c4: bd00b3ff     	str	s31, [sp, #0xb0]
  4d86c8: 52800000     	mov	w0, #0x0                // =0
  4d86cc: 94114433     	bl	0x929798 <Scr_MakeArray(int)>
  4d86d0: b940ebe0     	ldr	w0, [sp, #0xe8]
  4d86d4: bd40001f     	ldr	s31, [x0]
  4d86d8: bd00c7ff     	str	s31, [sp, #0xc4]
  4d86dc: 9000a440     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  4d86e0: b9406400     	ldr	w0, [x0, #0x64]
  4d86e4: b9401c00     	ldr	w0, [x0, #0x1c]
  4d86e8: 7100001f     	cmp	w0, #0x0
  4d86ec: 54000060     	b.eq	0x4d86f8 <Scr_PhysicsTrace()+0x42c>
  4d86f0: 52800000     	mov	w0, #0x0                // =0
  4d86f4: 94113977     	bl	0x926cd0 <Scr_ClearOutParams(int)>
  4d86f8: 9000a440     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  4d86fc: b9406400     	ldr	w0, [x0, #0x64]
  4d8700: b9401001     	ldr	w1, [x0, #0x10]
  4d8704: 9000a440     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  4d8708: b9406400     	ldr	w0, [x0, #0x64]
  4d870c: b9400400     	ldr	w0, [x0, #0x4]
  4d8710: 6b00003f     	cmp	w1, w0
  4d8714: 54000081     	b.ne	0x4d8724 <Scr_PhysicsTrace()+0x458>
  4d8718: d0006840     	adrp	x0, 0x11e2000 <NAN+0x420>
  4d871c: 113b6000     	add	w0, w0, #0xed8
  4d8720: 942c5669     	bl	0xfee0c4 <Sys_Error(char*, ...)>
  4d8724: 9000a440     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  4d8728: b9406400     	ldr	w0, [x0, #0x64]
  4d872c: b9401000     	ldr	w0, [x0, #0x10]
  4d8730: 11002000     	add	w0, w0, #0x8
  4d8734: 2a0003e1     	mov	w1, w0
  4d8738: 9000a440     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  4d873c: b9406400     	ldr	w0, [x0, #0x64]
  4d8740: b9001001     	str	w1, [x0, #0x10]
  4d8744: 9000a440     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  4d8748: b9406400     	ldr	w0, [x0, #0x64]
  4d874c: b9401800     	ldr	w0, [x0, #0x18]
  4d8750: 11000401     	add	w1, w0, #0x1
  4d8754: 9000a440     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  4d8758: b9406400     	ldr	w0, [x0, #0x64]
  4d875c: b9001801     	str	w1, [x0, #0x18]
  4d8760: 9000a440     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  4d8764: b9406400     	ldr	w0, [x0, #0x64]
  4d8768: b9401000     	ldr	w0, [x0, #0x10]
  4d876c: 528000c1     	mov	w1, #0x6                // =6
  4d8770: b9000001     	str	w1, [x0]
  4d8774: 9000a440     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  4d8778: b9406400     	ldr	w0, [x0, #0x64]
  4d877c: b9401000     	ldr	w0, [x0, #0x10]
  4d8780: bd40c7ff     	ldr	s31, [sp, #0xc4]
  4d8784: bd00041f     	str	s31, [x0, #0x4]
  4d8788: f000a420     	adrp	x0, 0x195f000 <_GLOBAL_OFFSET_TABLE_+0x8670>
  4d878c: b94a6800     	ldr	w0, [x0, #0xa68]
  4d8790: 7940d400     	ldrh	w0, [x0, #0x6a]
  4d8794: 2a0003e1     	mov	w1, w0
  4d8798: 52800000     	mov	w0, #0x0                // =0
  4d879c: 94113196     	bl	0x924df4 <Scr_AddArrayStringIndexed(int, unsigned int)>
  4d87a0: 9102a3e0     	add	x0, sp, #0xa8
  4d87a4: 2a0003e1     	mov	w1, w0
  4d87a8: 52800000     	mov	w0, #0x0                // =0
  4d87ac: 9411372e     	bl	0x926464 <Scr_AddVector(int, vec3_t*)>
  4d87b0: f000a420     	adrp	x0, 0x195f000 <_GLOBAL_OFFSET_TABLE_+0x8670>
  4d87b4: b94a6800     	ldr	w0, [x0, #0xa68]
  4d87b8: 79417400     	ldrh	w0, [x0, #0xba]
  4d87bc: 2a0003e1     	mov	w1, w0
  4d87c0: 52800000     	mov	w0, #0x0                // =0
  4d87c4: 9411318c     	bl	0x924df4 <Scr_AddArrayStringIndexed(int, unsigned int)>
  4d87c8: b940e3e0     	ldr	w0, [sp, #0xe0]
  4d87cc: b9400000     	ldr	w0, [x0]
  4d87d0: 7100081f     	cmp	w0, #0x2
  4d87d4: 540002a0     	b.eq	0x4d8828 <Scr_PhysicsTrace()+0x55c>
  4d87d8: b940e3e0     	ldr	w0, [sp, #0xe0]
  4d87dc: b9400000     	ldr	w0, [x0]
  4d87e0: 71000c1f     	cmp	w0, #0x3
  4d87e4: 54000220     	b.eq	0x4d8828 <Scr_PhysicsTrace()+0x55c>
  4d87e8: b940e3e0     	ldr	w0, [sp, #0xe0]
  4d87ec: b9400000     	ldr	w0, [x0]
  4d87f0: 7100101f     	cmp	w0, #0x4
  4d87f4: 540001a0     	b.eq	0x4d8828 <Scr_PhysicsTrace()+0x55c>
  4d87f8: b940e3e0     	ldr	w0, [sp, #0xe0]
  4d87fc: b9400000     	ldr	w0, [x0]
  4d8800: 7100041f     	cmp	w0, #0x1
  4d8804: 54000121     	b.ne	0x4d8828 <Scr_PhysicsTrace()+0x55c>
  4d8808: b940dfe0     	ldr	w0, [sp, #0xdc]
  4d880c: 79400000     	ldrh	w0, [x0]
  4d8810: 710ffc1f     	cmp	w0, #0x3ff
  4d8814: 540000a0     	b.eq	0x4d8828 <Scr_PhysicsTrace()+0x55c>
  4d8818: b940dfe0     	ldr	w0, [sp, #0xdc]
  4d881c: 79400000     	ldrh	w0, [x0]
  4d8820: 710ff81f     	cmp	w0, #0x3fe
  4d8824: 540004e1     	b.ne	0x4d88c0 <Scr_PhysicsTrace()+0x5f4>
  4d8828: 9000a440     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  4d882c: b9406400     	ldr	w0, [x0, #0x64]
  4d8830: b9401c00     	ldr	w0, [x0, #0x1c]
  4d8834: 7100001f     	cmp	w0, #0x0
  4d8838: 54000060     	b.eq	0x4d8844 <Scr_PhysicsTrace()+0x578>
  4d883c: 52800000     	mov	w0, #0x0                // =0
  4d8840: 94113924     	bl	0x926cd0 <Scr_ClearOutParams(int)>
  4d8844: 9000a440     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  4d8848: b9406400     	ldr	w0, [x0, #0x64]
  4d884c: b9401001     	ldr	w1, [x0, #0x10]
  4d8850: 9000a440     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  4d8854: b9406400     	ldr	w0, [x0, #0x64]
  4d8858: b9400400     	ldr	w0, [x0, #0x4]
  4d885c: 6b00003f     	cmp	w1, w0
  4d8860: 54000081     	b.ne	0x4d8870 <Scr_PhysicsTrace()+0x5a4>
  4d8864: d0006840     	adrp	x0, 0x11e2000 <NAN+0x420>
  4d8868: 113b6000     	add	w0, w0, #0xed8
  4d886c: 942c5616     	bl	0xfee0c4 <Sys_Error(char*, ...)>
  4d8870: 9000a440     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  4d8874: b9406400     	ldr	w0, [x0, #0x64]
  4d8878: b9401000     	ldr	w0, [x0, #0x10]
  4d887c: 11002000     	add	w0, w0, #0x8
  4d8880: 2a0003e1     	mov	w1, w0
  4d8884: 9000a440     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  4d8888: b9406400     	ldr	w0, [x0, #0x64]
  4d888c: b9001001     	str	w1, [x0, #0x10]
  4d8890: 9000a440     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  4d8894: b9406400     	ldr	w0, [x0, #0x64]
  4d8898: b9401800     	ldr	w0, [x0, #0x18]
  4d889c: 11000401     	add	w1, w0, #0x1
  4d88a0: 9000a440     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  4d88a4: b9406400     	ldr	w0, [x0, #0x64]
  4d88a8: b9001801     	str	w1, [x0, #0x18]
  4d88ac: 9000a440     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  4d88b0: b9406400     	ldr	w0, [x0, #0x64]
  4d88b4: b9401000     	ldr	w0, [x0, #0x10]
  4d88b8: b900001f     	str	wzr, [x0]
  4d88bc: 14000015     	b	0x4d8910 <Scr_PhysicsTrace()+0x644>
  4d88c0: b940dfe0     	ldr	w0, [sp, #0xdc]
  4d88c4: 79400000     	ldrh	w0, [x0]
  4d88c8: 2a0003e2     	mov	w2, w0
  4d88cc: b000a421     	adrp	x1, 0x195d000 <_GLOBAL_OFFSET_TABLE_+0x6670>
  4d88d0: b94c1c21     	ldr	w1, [x1, #0xc1c]
  4d88d4: 52806380     	mov	w0, #0x31c              // =796
  4d88d8: 1b007c40     	mul	w0, w2, w0
  4d88dc: 93407c00     	sxtw	x0, w0
  4d88e0: b8606821     	ldr	w1, [x1, x0]
  4d88e4: b000a420     	adrp	x0, 0x195d000 <_GLOBAL_OFFSET_TABLE_+0x6670>
  4d88e8: b94fd400     	ldr	w0, [x0, #0xfd4]
  4d88ec: b9400000     	ldr	w0, [x0]
  4d88f0: 2a0003e3     	mov	w3, w0
  4d88f4: 52800002     	mov	w2, #0x0                // =0
  4d88f8: 52800000     	mov	w0, #0x0                // =0
  4d88fc: 97f315ed     	bl	0x19e0b0 <unsigned int Scr_GetEntityId<scriptInstance_t__enumerators, int, int, unsigned int>(scriptInstance_t__enumerators, int, int, unsigned int)>
  4d8900: b900fbe0     	str	w0, [sp, #0xf8]
  4d8904: b940fbe1     	ldr	w1, [sp, #0xf8]
  4d8908: 52800000     	mov	w0, #0x0                // =0
  4d890c: 9411343d     	bl	0x925a00 <Scr_AddObject(int, unsigned int)>
  4d8910: f000a420     	adrp	x0, 0x195f000 <_GLOBAL_OFFSET_TABLE_+0x8670>
  4d8914: b94a6800     	ldr	w0, [x0, #0xa68]
  4d8918: 7940b400     	ldrh	w0, [x0, #0x5a]
  4d891c: 2a0003e1     	mov	w1, w0
  4d8920: 52800000     	mov	w0, #0x0                // =0
  4d8924: 94113134     	bl	0x924df4 <Scr_AddArrayStringIndexed(int, unsigned int)>
  4d8928: b940ebe0     	ldr	w0, [sp, #0xe8]
  4d892c: bd40001e     	ldr	s30, [x0]
  4d8930: d000a420     	adrp	x0, 0x195e000 <_GLOBAL_OFFSET_TABLE_+0x7670>
  4d8934: b94c8c00     	ldr	w0, [x0, #0xc8c]
  4d8938: bd40001f     	ldr	s31, [x0]
  4d893c: 1e3f23d0     	fcmpe	s30, s31
  4d8940: 5400004a     	b.ge	0x4d8948 <Scr_PhysicsTrace()+0x67c>
  4d8944: 1400003f     	b	0x4d8a40 <Scr_PhysicsTrace()+0x774>
  4d8948: bd40cfff     	ldr	s31, [sp, #0xcc]
  4d894c: bd00bfff     	str	s31, [sp, #0xbc]
  4d8950: bd40d3ff     	ldr	s31, [sp, #0xd0]
  4d8954: bd00bbff     	str	s31, [sp, #0xb8]
  4d8958: bd40cbff     	ldr	s31, [sp, #0xc8]
  4d895c: bd00c3ff     	str	s31, [sp, #0xc0]
  4d8960: bd40cfff     	ldr	s31, [sp, #0xcc]
  4d8964: 1e3f0bfe     	fmul	s30, s31, s31
  4d8968: bd40d3ff     	ldr	s31, [sp, #0xd0]
  4d896c: 1e3f0bff     	fmul	s31, s31, s31
  4d8970: 1e3f2bde     	fadd	s30, s30, s31
  4d8974: bd40cbff     	ldr	s31, [sp, #0xc8]
  4d8978: 1e3f0bff     	fmul	s31, s31, s31
  4d897c: 1e3f2bdf     	fadd	s31, s30, s31
  4d8980: 1e2043e0     	fmov	s0, s31
  4d8984: 97f43dbd     	bl	0x1e8078 <sqrtf(float)>
  4d8988: bd00cbe0     	str	s0, [sp, #0xc8]
  4d898c: bd40cbff     	ldr	s31, [sp, #0xc8]
  4d8990: bd00f7ff     	str	s31, [sp, #0xf4]
  4d8994: bd40cbff     	ldr	s31, [sp, #0xc8]
  4d8998: 1e2023f8     	fcmpe	s31, #0.0
  4d899c: 54000049     	b.ls	0x4d89a4 <Scr_PhysicsTrace()+0x6d8>
  4d89a0: 14000005     	b	0x4d89b4 <Scr_PhysicsTrace()+0x6e8>
  4d89a4: d000a420     	adrp	x0, 0x195e000 <_GLOBAL_OFFSET_TABLE_+0x7670>
  4d89a8: b94c8c00     	ldr	w0, [x0, #0xc8c]
  4d89ac: bd40001f     	ldr	s31, [x0]
  4d89b0: bd00f7ff     	str	s31, [sp, #0xf4]
  4d89b4: d000a420     	adrp	x0, 0x195e000 <_GLOBAL_OFFSET_TABLE_+0x7670>
  4d89b8: b94c8c00     	ldr	w0, [x0, #0xc8c]
  4d89bc: bd40001e     	ldr	s30, [x0]
  4d89c0: bd40f7ff     	ldr	s31, [sp, #0xf4]
  4d89c4: 1e3f1bdf     	fdiv	s31, s30, s31
  4d89c8: bd00f7ff     	str	s31, [sp, #0xf4]
  4d89cc: bd40bbfe     	ldr	s30, [sp, #0xb8]
  4d89d0: bd40f7ff     	ldr	s31, [sp, #0xf4]
  4d89d4: 1e3f0bdf     	fmul	s31, s30, s31
  4d89d8: bd00bbff     	str	s31, [sp, #0xb8]
  4d89dc: bd40bffe     	ldr	s30, [sp, #0xbc]
  4d89e0: bd40f7ff     	ldr	s31, [sp, #0xf4]
  4d89e4: 1e3f0bdf     	fmul	s31, s30, s31
  4d89e8: bd00bfff     	str	s31, [sp, #0xbc]
  4d89ec: bd40c3fe     	ldr	s30, [sp, #0xc0]
  4d89f0: bd40f7ff     	ldr	s31, [sp, #0xf4]
  4d89f4: 1e3f0bdf     	fmul	s31, s30, s31
  4d89f8: bd00c3ff     	str	s31, [sp, #0xc0]
  4d89fc: 9102e3e0     	add	x0, sp, #0xb8
  4d8a00: 2a0003e1     	mov	w1, w0
  4d8a04: 52800000     	mov	w0, #0x0                // =0
  4d8a08: 94113697     	bl	0x926464 <Scr_AddVector(int, vec3_t*)>
  4d8a0c: f000a420     	adrp	x0, 0x195f000 <_GLOBAL_OFFSET_TABLE_+0x8670>
  4d8a10: b94a6800     	ldr	w0, [x0, #0xa68]
  4d8a14: 79416000     	ldrh	w0, [x0, #0xb0]
  4d8a18: 2a0003e1     	mov	w1, w0
  4d8a1c: 52800000     	mov	w0, #0x0                // =0
  4d8a20: 941130f5     	bl	0x924df4 <Scr_AddArrayStringIndexed(int, unsigned int)>
  4d8a24: f000a420     	adrp	x0, 0x195f000 <_GLOBAL_OFFSET_TABLE_+0x8670>
  4d8a28: b94a6800     	ldr	w0, [x0, #0xa68]
  4d8a2c: 79415c00     	ldrh	w0, [x0, #0xae]
  4d8a30: 2a0003e1     	mov	w1, w0
  4d8a34: 52800000     	mov	w0, #0x0                // =0
  4d8a38: 9411317b     	bl	0x925024 <Scr_AddConstString(int, unsigned int)>
  4d8a3c: 14000026     	b	0x4d8ad4 <Scr_PhysicsTrace()+0x808>
  4d8a40: b940efe1     	ldr	w1, [sp, #0xec]
  4d8a44: 52800000     	mov	w0, #0x0                // =0
  4d8a48: 94113687     	bl	0x926464 <Scr_AddVector(int, vec3_t*)>
  4d8a4c: f000a420     	adrp	x0, 0x195f000 <_GLOBAL_OFFSET_TABLE_+0x8670>
  4d8a50: b94a6800     	ldr	w0, [x0, #0xa68]
  4d8a54: 79416000     	ldrh	w0, [x0, #0xb0]
  4d8a58: 2a0003e1     	mov	w1, w0
  4d8a5c: 52800000     	mov	w0, #0x0                // =0
  4d8a60: 941130e5     	bl	0x924df4 <Scr_AddArrayStringIndexed(int, unsigned int)>
  4d8a64: b940e7e0     	ldr	w0, [sp, #0xe4]
  4d8a68: b9400000     	ldr	w0, [x0]
  4d8a6c: 13147c00     	asr	w0, w0, #20
  4d8a70: 12001400     	and	w0, w0, #0x3f
  4d8a74: b900fbe0     	str	w0, [sp, #0xf8]
  4d8a78: b940fbe0     	ldr	w0, [sp, #0xf8]
  4d8a7c: 51000400     	sub	w0, w0, #0x1
  4d8a80: 7100781f     	cmp	w0, #0x1e
  4d8a84: 54000208     	b.hi	0x4d8ac4 <Scr_PhysicsTrace()+0x7f8>
  4d8a88: 9000a440     	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  4d8a8c: b94be400     	ldr	w0, [x0, #0xbe4]
  4d8a90: 2a0003e2     	mov	w2, w0
  4d8a94: b940fbe0     	ldr	w0, [sp, #0xf8]
  4d8a98: 51000401     	sub	w1, w0, #0x1
  4d8a9c: 2a0103e0     	mov	w0, w1
  4d8aa0: 531e7400     	lsl	w0, w0, #2
  4d8aa4: 0b010000     	add	w0, w0, w1
  4d8aa8: 531e7400     	lsl	w0, w0, #2
  4d8aac: 93407c00     	sxtw	x0, w0
  4d8ab0: b8606840     	ldr	w0, [x2, x0]
  4d8ab4: 2a0003e1     	mov	w1, w0
  4d8ab8: 52800000     	mov	w0, #0x0                // =0
  4d8abc: 94113450     	bl	0x925bfc <Scr_AddString(int, char*)>
  4d8ac0: 14000005     	b	0x4d8ad4 <Scr_PhysicsTrace()+0x808>
  4d8ac4: d0006840     	adrp	x0, 0x11e2000 <NAN+0x420>
  4d8ac8: 113be001     	add	w1, w0, #0xef8
  4d8acc: 52800000     	mov	w0, #0x0                // =0
  4d8ad0: 9411344b     	bl	0x925bfc <Scr_AddString(int, char*)>
  4d8ad4: f000a420     	adrp	x0, 0x195f000 <_GLOBAL_OFFSET_TABLE_+0x8670>
  4d8ad8: b94a6800     	ldr	w0, [x0, #0xa68]
  4d8adc: 7941cc00     	ldrh	w0, [x0, #0xe6]
  4d8ae0: 2a0003e1     	mov	w1, w0
  4d8ae4: 52800000     	mov	w0, #0x0                // =0
  4d8ae8: 941130c3     	bl	0x924df4 <Scr_AddArrayStringIndexed(int, unsigned int)>
  4d8aec: d503201f     	nop
  4d8af0: a8d07bfd     	ldp	x29, x30, [sp], #0x100
  4d8af4: d65f03c0     	ret
