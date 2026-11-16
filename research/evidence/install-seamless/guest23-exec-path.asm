# Guest 2.3 t6zm_guest.elf sha256 ea0004e48e55d75da037fd951726faf648a9a595f61ae3a8b05a84447ed0eeba
# from T6Requiem.apk v2.3.0-beta sha256 a434d2f6fe7c48ad57c5341689f797190cbb4edb6f8d0b3d86aa681db0e1f1b9 (GitHub release asset digest)
# llvm-objdump -d --no-show-raw-insn; one block per function

0079dc98 <_Z12GScr_SetDvarv>:
  79dc98:      	sub	sp, sp, #0x840
  79dc9c:      	stp	x29, x30, [sp]
  79dca0:      	mov	x29, sp
  79dca4:      	mov	w1, #0x0                // =0
  79dca8:      	mov	w0, #0x0                // =0
  79dcac:      	bl	0x927db8 <_Z18Scr_GetConstStringij>
  79dcb0:      	str	w0, [sp, #0x834]
  79dcb4:      	ldr	w0, [sp, #0x834]
  79dcb8:      	cmp	w0, #0x0
  79dcbc:      	b.ne	0x79dcc8 <_Z12GScr_SetDvarv+0x30>
  79dcc0:      	str	wzr, [sp, #0x838]
  79dcc4:      	b	0x79dcf8 <_Z12GScr_SetDvarv+0x60>
  79dcc8:      	adrp	x0, 0x195d000 <_GLOBAL_OFFSET_TABLE_+0x6670>
  79dccc:      	ldr	w0, [x0, #0xa20]
  79dcd0:      	ldr	w2, [x0]
  79dcd4:      	ldr	w1, [sp, #0x834]
  79dcd8:      	mov	w0, w1
  79dcdc:      	lsl	w0, w0, #1
  79dce0:      	add	w0, w0, w1
  79dce4:      	lsl	w0, w0, #3
  79dce8:      	add	w0, w0, #0x4
  79dcec:      	mov	w1, w2
  79dcf0:      	add	w0, w0, w1
  79dcf4:      	str	w0, [sp, #0x838]
  79dcf8:      	ldr	w0, [sp, #0x838]
  79dcfc:      	bl	0x9ad384 <_Z16Dvar_IsValidNamePc>
  79dd00:      	strb	w0, [sp, #0x833]
  79dd04:      	ldrb	w0, [sp, #0x833]
  79dd08:      	eor	w0, w0, #0x1
  79dd0c:      	and	w0, w0, #0xff
  79dd10:      	and	w0, w0, #0x1
  79dd14:      	cmp	w0, #0x0
  79dd18:      	b.eq	0x79dd50 <_Z12GScr_SetDvarv+0xb8>
  79dd1c:      	ldr	w1, [sp, #0x838]
  79dd20:      	adrp	x0, 0x11ff000 <_ZL3NAN+0x640>
  79dd24:      	add	w0, w0, #0xd00
  79dd28:      	bl	0xeed090 <_Z2vaPcz>
  79dd2c:      	str	w0, [sp, #0x83c]
  79dd30:      	ldr	w1, [sp, #0x83c]
  79dd34:      	mov	w0, #0x0                // =0
  79dd38:      	bl	0x4dc320 <_Z19Scr_SetErrorMessageiPc>
  79dd3c:      	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  79dd40:      	ldr	w0, [x0, #0x64]
  79dd44:      	strb	wzr, [x0, #0x16]
  79dd48:      	mov	w0, #0x0                // =0
  79dd4c:      	bl	0x4cf150 <_Z17Scr_ErrorInternali>
  79dd50:      	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  79dd54:      	ldr	w0, [x0, #0x64]
  79dd58:      	ldr	w0, [x0, #0x1c]
  79dd5c:      	cmp	w0, #0x1
  79dd60:      	b.hi	0x79ddf8 <_Z12GScr_SetDvarv+0x160>
  79dd64:      	mov	w1, #0x2                // =2
  79dd68:      	adrp	x0, 0x11ff000 <_ZL3NAN+0x640>
  79dd6c:      	add	w0, w0, #0xd28
  79dd70:      	bl	0xeed090 <_Z2vaPcz>
  79dd74:      	str	w0, [sp, #0x83c]
  79dd78:      	ldr	w1, [sp, #0x83c]
  79dd7c:      	mov	w0, #0x0                // =0
  79dd80:      	bl	0x4dc320 <_Z19Scr_SetErrorMessageiPc>
  79dd84:      	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  79dd88:      	ldr	w0, [x0, #0x64]
  79dd8c:      	strb	wzr, [x0, #0x16]
  79dd90:      	mov	w0, #0x0                // =0
  79dd94:      	bl	0x4cf150 <_Z17Scr_ErrorInternali>
  79dd98:      	b	0x79dda0 <_Z12GScr_SetDvarv+0x108>
  79dd9c:      	nop
  79dda0:      	mov	w1, #0x1                // =1
  79dda4:      	mov	w0, #0x0                // =0
  79dda8:      	bl	0x927db8 <_Z18Scr_GetConstStringij>
  79ddac:      	str	w0, [sp, #0x834]
  79ddb0:      	ldr	w0, [sp, #0x834]
  79ddb4:      	cmp	w0, #0x0
  79ddb8:      	b.ne	0x79ddc4 <_Z12GScr_SetDvarv+0x12c>
  79ddbc:      	str	wzr, [sp, #0x83c]
  79ddc0:      	b	0x79de50 <_Z12GScr_SetDvarv+0x1b8>
  79ddc4:      	adrp	x0, 0x195d000 <_GLOBAL_OFFSET_TABLE_+0x6670>
  79ddc8:      	ldr	w0, [x0, #0xa20]
  79ddcc:      	ldr	w2, [x0]
  79ddd0:      	ldr	w1, [sp, #0x834]
  79ddd4:      	mov	w0, w1
  79ddd8:      	lsl	w0, w0, #1
  79dddc:      	add	w0, w0, w1
  79dde0:      	lsl	w0, w0, #3
  79dde4:      	add	w0, w0, #0x4
  79dde8:      	mov	w1, w2
  79ddec:      	add	w0, w0, w1
  79ddf0:      	str	w0, [sp, #0x83c]
  79ddf4:      	b	0x79de50 <_Z12GScr_SetDvarv+0x1b8>
  79ddf8:      	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  79ddfc:      	ldr	w0, [x0, #0x64]
  79de00:      	ldr	w0, [x0, #0x10]
  79de04:      	sub	w0, w0, #0x8
  79de08:      	mov	w0, w0
  79de0c:      	ldr	w0, [x0]
  79de10:      	cmp	w0, #0x3
  79de14:      	b.ne	0x79dd9c <_Z12GScr_SetDvarv+0x104>
  79de18:      	adrp	x0, 0x1960000 <_GLOBAL_OFFSET_TABLE_+0x9670>
  79de1c:      	ldr	w0, [x0, #0x64]
  79de20:      	ldr	w0, [x0, #0x1c]
  79de24:      	sub	w0, w0, #0x1
  79de28:      	mov	w1, w0
  79de2c:      	add	x0, sp, #0x420
  79de30:      	mov	w4, #0x400              // =1024
  79de34:      	mov	w3, w0
  79de38:      	adrp	x0, 0x11ff000 <_ZL3NAN+0x640>
  79de3c:      	add	w2, w0, #0xd48
  79de40:      	mov	w0, #0x1                // =1
  79de44:      	bl	0xa6f434 <_Z26Scr_ConstructMessageStringiiPcS_j>
  79de48:      	add	x0, sp, #0x420
  79de4c:      	str	w0, [sp, #0x83c]
  79de50:      	add	x0, sp, #0x18
  79de54:      	mov	w1, w0
  79de58:      	ldr	w0, [sp, #0x83c]
  79de5c:      	bl	0x64280c <_Z14CleanDvarValuePcS_>
  79de60:      	ldr	w0, [sp, #0x838]
  79de64:      	cmp	w0, #0x0
  79de68:      	b.eq	0x79deb8 <_Z12GScr_SetDvarv+0x220>
  79de6c:      	ldr	w0, [sp, #0x838]
  79de70:      	ldrsb	w0, [x0]
  79de74:      	cmp	w0, #0x0
  79de78:      	b.eq	0x79deb8 <_Z12GScr_SetDvarv+0x220>
  79de7c:      	mov	w1, #0x0                // =0
  79de80:      	ldr	w0, [sp, #0x838]
  79de84:      	bl	0x8bccf4 <_Z14Com_HashStringPci>
  79de88:      	str	w0, [sp, #0x82c]
  79de8c:      	ldr	w0, [sp, #0x82c]
  79de90:      	bl	0x6f1340 <_Z21Dvar_FindMalleableVari>
  79de94:      	str	w0, [sp, #0x828]
  79de98:      	ldr	w0, [sp, #0x828]
  79de9c:      	cmp	w0, #0x0
  79dea0:      	b.eq	0x79deb8 <_Z12GScr_SetDvarv+0x220>
  79dea4:      	mov	w2, #0x0                // =0
  79dea8:      	ldr	w1, [sp, #0x83c]
  79deac:      	ldr	w0, [sp, #0x828]
  79deb0:      	bl	0x9adeec <_Z28Dvar_SetFromStringFromSourceP6dvar_tPci>
  79deb4:      	b	0x79ded0 <_Z12GScr_SetDvarv+0x238>
  79deb8:      	adrp	x0, 0x11ff000 <_ZL3NAN+0x640>
  79debc:      	add	w3, w0, #0xd58
  79dec0:      	mov	w2, #0x4000             // =16384
  79dec4:      	ldr	w1, [sp, #0x83c]
  79dec8:      	ldr	w0, [sp, #0x838]
  79decc:      	bl	0x9ab538 <_Z20_Dvar_RegisterStringPcS_jS_>
  79ded0:      	ldr	w0, [sp, #0x838]
  79ded4:      	cmp	w0, #0x0
  79ded8:      	b.eq	0x79df20 <_Z12GScr_SetDvarv+0x288>
  79dedc:      	ldr	w0, [sp, #0x838]
  79dee0:      	ldrsb	w0, [x0]
  79dee4:      	cmp	w0, #0x0
  79dee8:      	b.eq	0x79df20 <_Z12GScr_SetDvarv+0x288>
  79deec:      	mov	w1, #0x0                // =0
  79def0:      	ldr	w0, [sp, #0x838]
  79def4:      	bl	0x8bccf4 <_Z14Com_HashStringPci>
  79def8:      	str	w0, [sp, #0x82c]
  79defc:      	ldr	w0, [sp, #0x82c]
  79df00:      	bl	0x6f1340 <_Z21Dvar_FindMalleableVari>
  79df04:      	str	w0, [sp, #0x828]
  79df08:      	ldr	w0, [sp, #0x828]
  79df0c:      	ldr	w0, [x0, #0xc]
  79df10:      	orr	w1, w0, #0x400
  79df14:      	ldr	w0, [sp, #0x828]
  79df18:      	str	w1, [x0, #0xc]
  79df1c:      	b	0x79df30 <_Z12GScr_SetDvarv+0x298>
  79df20:      	ldr	w0, [sp, #0x824]
  79df24:      	orr	w0, w0, #0x400
  79df28:      	str	w0, [sp, #0x824]
  79df2c:      	nop
  79df30:      	ldp	x29, x30, [sp]
  79df34:      	add	sp, sp, #0x840
  79df38:      	ret


009b0a68 <_Z11Dvar_SetA_fv>:
  9b0a68:      	stp	x29, x30, [sp, #-0x20]!
  9b0a6c:      	mov	x29, sp
  9b0a70:      	bl	0x9af420 <_ZL8Cmd_Argcv>
  9b0a74:      	cmp	w0, #0x2
  9b0a78:      	cset	w0, le
  9b0a7c:      	and	w0, w0, #0xff
  9b0a80:      	and	w0, w0, #0x1
  9b0a84:      	cmp	w0, #0x0
  9b0a88:      	b.eq	0x9b0aa0 <_Z11Dvar_SetA_fv+0x38>
  9b0a8c:      	adrp	x0, 0x121c000 <_ZL3NAN+0x180>
  9b0a90:      	add	w1, w0, #0x860
  9b0a94:      	mov	w0, #0x0                // =0
  9b0a98:      	bl	0x8fc668 <_Z10Com_PrintfiPcz>
  9b0a9c:      	b	0x9b0af8 <_Z11Dvar_SetA_fv+0x90>
  9b0aa0:      	bl	0x9b09a8 <_Z10Dvar_Set_fv>
  9b0aa4:      	bl	0x9af420 <_ZL8Cmd_Argcv>
  9b0aa8:      	cmp	w0, #0x1
  9b0aac:      	cset	w0, gt
  9b0ab0:      	and	w0, w0, #0xff
  9b0ab4:      	and	w0, w0, #0x1
  9b0ab8:      	cmp	w0, #0x0
  9b0abc:      	b.eq	0x9b0af4 <_Z11Dvar_SetA_fv+0x8c>
  9b0ac0:      	mov	w0, #0x1                // =1
  9b0ac4:      	bl	0x32ee44 <_Z8Cmd_Argvi>
  9b0ac8:      	mov	w0, w0
  9b0acc:      	bl	0x9ac5e4 <_Z12Dvar_FindVarPc>
  9b0ad0:      	str	w0, [sp, #0x1c]
  9b0ad4:      	ldr	w0, [sp, #0x1c]
  9b0ad8:      	cmp	w0, #0x0
  9b0adc:      	b.eq	0x9b0af4 <_Z11Dvar_SetA_fv+0x8c>
  9b0ae0:      	ldr	w0, [sp, #0x1c]
  9b0ae4:      	ldr	w0, [x0, #0xc]
  9b0ae8:      	orr	w1, w0, #0x1
  9b0aec:      	ldr	w0, [sp, #0x1c]
  9b0af0:      	str	w1, [x0, #0xc]
  9b0af4:      	nop
  9b0af8:      	ldp	x29, x30, [sp], #0x20
  9b0afc:      	ret


00910a64 <_ZL16scrpluto_cmdExeci>:
  910a64:      	sub	sp, sp, #0x420
  910a68:      	stp	x29, x30, [sp]
  910a6c:      	mov	x29, sp
  910a70:      	str	w0, [sp, #0x1c]
  910a74:      	mov	w1, #0x0                // =0
  910a78:      	ldr	w0, [sp, #0x1c]
  910a7c:      	bl	0x928cc0 <_Z13Scr_GetStringij>
  910a80:      	mov	w0, w0
  910a84:      	add	x4, sp, #0x20
  910a88:      	mov	w3, w0
  910a8c:      	adrp	x0, 0x1216000 <_ZL3NAN+0x140>
  910a90:      	add	w2, w0, #0x780
  910a94:      	mov	w1, #0x3fe              // =1022
  910a98:      	mov	w0, w4
  910a9c:      	bl	0xc12010 <_Z9_snprintfPcjS_z>
  910aa0:      	strb	wzr, [sp, #0x41e]
  910aa4:      	add	x3, sp, #0x20
  910aa8:      	adrp	x0, 0x1216000 <_ZL3NAN+0x140>
  910aac:      	add	w2, w0, #0xeb8
  910ab0:      	mov	w1, #0x400              // =1024
  910ab4:      	mov	w0, w3
  910ab8:      	bl	0x90c904 <_ZL13scrcustom_catPciPKc>
  910abc:      	add	x0, sp, #0x20
  910ac0:      	mov	w1, w0
  910ac4:      	mov	w0, #0x0                // =0
  910ac8:      	bl	0x8da0c4 <_Z12Cbuf_AddTextjPc>
  910acc:      	nop
  910ad0:      	ldp	x29, x30, [sp]
  910ad4:      	add	sp, sp, #0x420
  910ad8:      	ret


00655548 <_Z10Cmd_Exec_fv>:
  655548:      	stp	x29, x30, [sp, #-0x130]!
  65554c:      	mov	x29, sp
  655550:      	bl	0x289ce4 <_Z23ghidra_engine_tls_arrayv>
  655554:      	mov	w0, w0
  655558:      	ldr	w0, [x0]
  65555c:      	add	w0, w0, #0x14
  655560:      	mov	w0, w0
  655564:      	ldr	w0, [x0]
  655568:      	add	w0, w0, #0x10
  65556c:      	mov	w0, w0
  655570:      	ldr	w0, [x0]
  655574:      	str	w0, [sp, #0x120]
  655578:      	ldr	w0, [sp, #0x120]
  65557c:      	ldr	w0, [x0]
  655580:      	str	w0, [sp, #0x124]
  655584:      	ldr	w0, [sp, #0x124]
  655588:      	add	w0, w0, #0x21
  65558c:      	lsl	w0, w0, #2
  655590:      	ldr	w1, [sp, #0x120]
  655594:      	add	w0, w1, w0
  655598:      	mov	w0, w0
  65559c:      	ldr	w0, [x0]
  6555a0:      	cmp	w0, #0x2
  6555a4:      	b.eq	0x6555bc <_Z10Cmd_Exec_fv+0x74>
  6555a8:      	adrp	x0, 0x11ef000 <_ZL3NAN+0x620>
  6555ac:      	add	w1, w0, #0x5f8
  6555b0:      	mov	w0, #0x0                // =0
  6555b4:      	bl	0x8fc668 <_Z10Com_PrintfiPcz>
  6555b8:      	b	0x6558f8 <_Z10Cmd_Exec_fv+0x3b0>
  6555bc:      	ldr	w0, [sp, #0x124]
  6555c0:      	add	w0, w0, #0x21
  6555c4:      	lsl	w0, w0, #2
  6555c8:      	ldr	w1, [sp, #0x120]
  6555cc:      	add	w0, w1, w0
  6555d0:      	mov	w0, w0
  6555d4:      	ldr	w0, [x0]
  6555d8:      	cmp	w0, #0x1
  6555dc:      	b.gt	0x6555f0 <_Z10Cmd_Exec_fv+0xa8>
  6555e0:      	adrp	x0, 0x11ef000 <_ZL3NAN+0x620>
  6555e4:      	add	w0, w0, #0x628
  6555e8:      	str	w0, [sp, #0x128]
  6555ec:      	b	0x655630 <_Z10Cmd_Exec_fv+0xe8>
  6555f0:      	ldr	w0, [sp, #0x124]
  6555f4:      	add	w0, w0, #0x29
  6555f8:      	lsl	w0, w0, #2
  6555fc:      	ldr	w1, [sp, #0x120]
  655600:      	add	w0, w1, w0
  655604:      	mov	w0, w0
  655608:      	ldr	w0, [x0]
  65560c:      	add	w0, w0, #0x4
  655610:      	mov	w0, w0
  655614:      	ldr	w0, [x0]
  655618:      	str	w0, [sp, #0x128]
  65561c:      	ldr	w0, [sp, #0x128]
  655620:      	cmp	w0, #0x0
  655624:      	b.ne	0x655630 <_Z10Cmd_Exec_fv+0xe8>
  655628:      	strb	wzr, [sp, #0x10]
  65562c:      	b	0x6556bc <_Z10Cmd_Exec_fv+0x174>
  655630:      	mov	w0, #0x80               // =128
  655634:      	str	w0, [sp, #0x124]
  655638:      	ldr	w0, [sp, #0x128]
  65563c:      	sub	w0, w0, #0x1
  655640:      	str	w0, [sp, #0x12c]
  655644:      	ldr	w0, [sp, #0x12c]
  655648:      	ldrb	w0, [x0, #0x1]
  65564c:      	strb	w0, [sp, #0x11f]
  655650:      	ldr	w0, [sp, #0x12c]
  655654:      	add	w0, w0, #0x1
  655658:      	str	w0, [sp, #0x12c]
  65565c:      	ldr	w0, [sp, #0x128]
  655660:      	sub	w0, w0, #0x1
  655664:      	mov	w0, w0
  655668:      	mvn	w0, w0
  65566c:      	mov	w1, w0
  655670:      	ldr	w0, [sp, #0x12c]
  655674:      	add	w0, w0, w1
  655678:      	mov	w0, w0
  65567c:      	sxtw	x0, w0
  655680:      	add	x1, sp, #0x10
  655684:      	ldrb	w2, [sp, #0x11f]
  655688:      	strb	w2, [x1, x0]
  65568c:      	ldrsb	w0, [sp, #0x11f]
  655690:      	cmp	w0, #0x0
  655694:      	b.eq	0x6556b4 <_Z10Cmd_Exec_fv+0x16c>
  655698:      	ldr	w0, [sp, #0x124]
  65569c:      	sub	w0, w0, #0x1
  6556a0:      	str	w0, [sp, #0x124]
  6556a4:      	ldr	w0, [sp, #0x124]
  6556a8:      	cmp	w0, #0x0
  6556ac:      	b.ne	0x655644 <_Z10Cmd_Exec_fv+0xfc>
  6556b0:      	b	0x6556b8 <_Z10Cmd_Exec_fv+0x170>
  6556b4:      	nop
  6556b8:      	strb	wzr, [sp, #0x11e]
  6556bc:      	add	x0, sp, #0x10
  6556c0:      	bl	0xee82f8 <_Z20Com_DefaultExtensionPc>
  6556c4:      	add	x0, sp, #0x10
  6556c8:      	mov	w2, w0
  6556cc:      	mov	w1, #0x0                // =0
  6556d0:      	mov	w0, #0x0                // =0
  6556d4:      	bl	0x6559a8 <_Z20Cmd_ExecFromFastFilejjPc>
  6556d8:      	strb	w0, [sp, #0x11d]
  6556dc:      	ldrb	w0, [sp, #0x11d]
  6556e0:      	eor	w0, w0, #0x1
  6556e4:      	and	w0, w0, #0xff
  6556e8:      	and	w0, w0, #0x1
  6556ec:      	cmp	w0, #0x0
  6556f0:      	b.eq	0x6558f4 <_Z10Cmd_Exec_fv+0x3ac>
  6556f4:      	add	x0, sp, #0x10
  6556f8:      	mov	w2, w0
  6556fc:      	mov	w1, #0x0                // =0
  655700:      	mov	w0, #0x0                // =0
  655704:      	bl	0x655900 <_Z16Cmd_ExecFromDiskjjPc>
  655708:      	strb	w0, [sp, #0x11d]
  65570c:      	ldrb	w0, [sp, #0x11d]
  655710:      	and	w0, w0, #0x1
  655714:      	cmp	w0, #0x0
  655718:      	b.eq	0x655780 <_Z10Cmd_Exec_fv+0x238>
  65571c:      	adrp	x0, 0x1956000 <LUI_UIElementMethods+0x3e0>
  655720:      	ldr	w0, [x0, #0xcfc]
  655724:      	ldr	w0, [x0]
  655728:      	cmp	w0, #0x4
  65572c:      	b.ne	0x6558f4 <_Z10Cmd_Exec_fv+0x3ac>
  655730:      	mov	w0, #0x0                // =0
  655734:      	bl	0x9b8924 <_Z10dwGetLobbyj>
  655738:      	str	w0, [sp, #0x114]
  65573c:      	ldr	w0, [sp, #0x114]
  655740:      	bl	0x23a7dc <_Z25bdLobbyService__getStatusP14bdLobbyService>
  655744:      	str	w0, [sp, #0x110]
  655748:      	ldr	w0, [sp, #0x110]
  65574c:      	cmp	w0, #0x2
  655750:      	b.ne	0x6558f4 <_Z10Cmd_Exec_fv+0x3ac>
  655754:      	str	xzr, [sp, #0x90]
  655758:      	add	x0, sp, #0x90
  65575c:      	mov	w1, w0
  655760:      	mov	w0, #0x0                // =0
  655764:      	bl	0x1017cb4 <_Z21Live_Base_UserGetXuidjPy>
  655768:      	ldr	x0, [sp, #0x90]
  65576c:      	mov	w2, #0x1                // =1
  655770:      	mov	x1, x0
  655774:      	mov	w0, #0x31               // =49
  655778:      	bl	0xdcfc44 <_Z21LiveTracker_WriteByIDjyi>
  65577c:      	b	0x6558f8 <_Z10Cmd_Exec_fv+0x3b0>
  655780:      	adrp	x0, 0x1983000 <ne_content_encodings_elements+0x38>
  655784:      	add	x0, x0, #0xe40
  655788:      	ldr	w0, [x0]
  65578c:      	cmp	x0, #0x0
  655790:      	b.eq	0x6557f0 <_Z10Cmd_Exec_fv+0x2a8>
  655794:      	adrp	x0, 0x1983000 <ne_content_encodings_elements+0x38>
  655798:      	add	x0, x0, #0xe40
  65579c:      	ldr	w1, [x0]
  6557a0:      	add	x0, sp, #0x10
  6557a4:      	blr	x1
  6557a8:      	str	w0, [sp, #0x118]
  6557ac:      	ldr	w0, [sp, #0x118]
  6557b0:      	cmp	w0, #0x0
  6557b4:      	b.eq	0x6557f0 <_Z10Cmd_Exec_fv+0x2a8>
  6557b8:      	add	x0, sp, #0x10
  6557bc:      	mov	w2, w0
  6557c0:      	adrp	x0, 0x11ef000 <_ZL3NAN+0x620>
  6557c4:      	add	w1, w0, #0x630
  6557c8:      	mov	w0, #0xa                // =10
  6557cc:      	bl	0x8fc668 <_Z10Com_PrintfiPcz>
  6557d0:      	ldr	w3, [sp, #0x118]
  6557d4:      	mov	w2, #0x0                // =0
  6557d8:      	mov	w1, #0x0                // =0
  6557dc:      	mov	w0, #0x0                // =0
  6557e0:      	bl	0x5c1f04 <_Z26Cbuf_ExecuteBufferInternaljjP9itemDef_sPc>
  6557e4:      	ldr	w0, [sp, #0x118]
  6557e8:      	bl	0xbf8b70 <_Z4freePv>
  6557ec:      	b	0x6558f8 <_Z10Cmd_Exec_fv+0x3b0>
  6557f0:      	adrp	x0, 0x1956000 <LUI_UIElementMethods+0x3e0>
  6557f4:      	ldr	w0, [x0, #0xcfc]
  6557f8:      	ldr	w0, [x0]
  6557fc:      	cmp	w0, #0x4
  655800:      	b.ne	0x655850 <_Z10Cmd_Exec_fv+0x308>
  655804:      	mov	w0, #0x0                // =0
  655808:      	bl	0x9b8924 <_Z10dwGetLobbyj>
  65580c:      	str	w0, [sp, #0x114]
  655810:      	ldr	w0, [sp, #0x114]
  655814:      	bl	0x23a7dc <_Z25bdLobbyService__getStatusP14bdLobbyService>
  655818:      	str	w0, [sp, #0x110]
  65581c:      	ldr	w0, [sp, #0x110]
  655820:      	cmp	w0, #0x2
  655824:      	b.ne	0x655850 <_Z10Cmd_Exec_fv+0x308>
  655828:      	str	xzr, [sp, #0x90]
  65582c:      	add	x0, sp, #0x90
  655830:      	mov	w1, w0
  655834:      	mov	w0, #0x0                // =0
  655838:      	bl	0x1017cb4 <_Z21Live_Base_UserGetXuidjPy>
  65583c:      	ldr	x0, [sp, #0x90]
  655840:      	mov	w2, #0x1                // =1
  655844:      	mov	x1, x0
  655848:      	mov	w0, #0x33               // =51
  65584c:      	bl	0xdcfc44 <_Z21LiveTracker_WriteByIDjyi>
  655850:      	bl	0x289ce4 <_Z23ghidra_engine_tls_arrayv>
  655854:      	mov	w0, w0
  655858:      	ldr	w0, [x0]
  65585c:      	add	w0, w0, #0x14
  655860:      	mov	w0, w0
  655864:      	ldr	w0, [x0]
  655868:      	add	w0, w0, #0x10
  65586c:      	mov	w0, w0
  655870:      	ldr	w0, [x0]
  655874:      	str	w0, [sp, #0x120]
  655878:      	ldr	w0, [sp, #0x120]
  65587c:      	ldr	w0, [x0]
  655880:      	add	w0, w0, #0x21
  655884:      	lsl	w0, w0, #2
  655888:      	ldr	w1, [sp, #0x120]
  65588c:      	add	w0, w1, w0
  655890:      	mov	w0, w0
  655894:      	ldr	w0, [x0]
  655898:      	cmp	w0, #0x1
  65589c:      	b.gt	0x6558b0 <_Z10Cmd_Exec_fv+0x368>
  6558a0:      	adrp	x0, 0x11ef000 <_ZL3NAN+0x620>
  6558a4:      	add	w0, w0, #0x628
  6558a8:      	str	w0, [sp, #0x128]
  6558ac:      	b	0x6558e0 <_Z10Cmd_Exec_fv+0x398>
  6558b0:      	ldr	w0, [sp, #0x120]
  6558b4:      	ldr	w0, [x0]
  6558b8:      	add	w0, w0, #0x29
  6558bc:      	lsl	w0, w0, #2
  6558c0:      	ldr	w1, [sp, #0x120]
  6558c4:      	add	w0, w1, w0
  6558c8:      	mov	w0, w0
  6558cc:      	ldr	w0, [x0]
  6558d0:      	add	w0, w0, #0x4
  6558d4:      	mov	w0, w0
  6558d8:      	ldr	w0, [x0]
  6558dc:      	str	w0, [sp, #0x128]
  6558e0:      	ldr	w2, [sp, #0x128]
  6558e4:      	adrp	x0, 0x11ef000 <_ZL3NAN+0x620>
  6558e8:      	add	w1, w0, #0x658
  6558ec:      	mov	w0, #0x1                // =1
  6558f0:      	bl	0x8fc368 <_Z14Com_PrintErroriPcz>
  6558f4:      	nop
  6558f8:      	ldp	x29, x30, [sp], #0x130
  6558fc:      	ret


00655900 <_Z16Cmd_ExecFromDiskjjPc>:
  655900:      	stp	x29, x30, [sp, #-0x30]!
  655904:      	mov	x29, sp
  655908:      	str	w0, [sp, #0x1c]
  65590c:      	str	w1, [sp, #0x18]
  655910:      	str	w2, [sp, #0x14]
  655914:      	add	x0, sp, #0x2c
  655918:      	mov	w1, w0
  65591c:      	ldr	w0, [sp, #0x14]
  655920:      	bl	0x8e54e0 <_Z11FS_ReadFilePcPPv>
  655924:      	ldr	w0, [sp, #0x2c]
  655928:      	cmp	x0, #0x0
  65592c:      	b.ne	0x65594c <_Z16Cmd_ExecFromDiskjjPc+0x4c>
  655930:      	ldr	w2, [sp, #0x14]
  655934:      	adrp	x0, 0x11ef000 <_ZL3NAN+0x620>
  655938:      	add	w1, w0, #0x670
  65593c:      	mov	w0, #0xa                // =10
  655940:      	bl	0x8fc668 <_Z10Com_PrintfiPcz>
  655944:      	mov	w0, #0x0                // =0
  655948:      	b	0x6559a0 <_Z16Cmd_ExecFromDiskjjPc+0xa0>
  65594c:      	ldr	w2, [sp, #0x14]
  655950:      	adrp	x0, 0x11ef000 <_ZL3NAN+0x620>
  655954:      	add	w1, w0, #0x698
  655958:      	mov	w0, #0xa                // =10
  65595c:      	bl	0x8fc668 <_Z10Com_PrintfiPcz>
  655960:      	ldr	w0, [sp, #0x2c]
  655964:      	mov	w3, w0
  655968:      	mov	w2, #0x0                // =0
  65596c:      	ldr	w1, [sp, #0x18]
  655970:      	ldr	w0, [sp, #0x1c]
  655974:      	bl	0x5c1f04 <_Z26Cbuf_ExecuteBufferInternaljjP9itemDef_sPc>
  655978:      	adrp	x0, 0x195d000 <_GLOBAL_OFFSET_TABLE_+0x6670>
  65597c:      	ldr	w0, [x0, #0x864]
  655980:      	ldr	w0, [x0]
  655984:      	sub	w1, w0, #0x1
  655988:      	adrp	x0, 0x195d000 <_GLOBAL_OFFSET_TABLE_+0x6670>
  65598c:      	ldr	w0, [x0, #0x864]
  655990:      	str	w1, [x0]
  655994:      	ldr	w0, [sp, #0x2c]
  655998:      	bl	0x8f2ce0 <_Z19Hunk_FreeTempMemoryPv>
  65599c:      	mov	w0, #0x1                // =1
  6559a0:      	ldp	x29, x30, [sp], #0x30
  6559a4:      	ret


006559a8 <_Z20Cmd_ExecFromFastFilejjPc>:
  6559a8:      	stp	x29, x30, [sp, #-0x30]!
  6559ac:      	mov	x29, sp
  6559b0:      	str	w0, [sp, #0x1c]
  6559b4:      	str	w1, [sp, #0x18]
  6559b8:      	str	w2, [sp, #0x14]
  6559bc:      	mov	w3, #-0x1               // =-1
  6559c0:      	mov	w2, #0x1                // =1
  6559c4:      	ldr	w1, [sp, #0x14]
  6559c8:      	mov	w0, #0x29               // =41
  6559cc:      	bl	0x9649b4 <_Z19DB_FindXAssetHeaderiPcbi>
  6559d0:      	str	w0, [sp, #0x28]
  6559d4:      	ldr	w0, [sp, #0x28]
  6559d8:      	cmp	x0, #0x0
  6559dc:      	b.ne	0x6559e8 <_Z20Cmd_ExecFromFastFilejjPc+0x40>
  6559e0:      	mov	w0, #0x0                // =0
  6559e4:      	b	0x655a24 <_Z20Cmd_ExecFromFastFilejjPc+0x7c>
  6559e8:      	ldr	w2, [sp, #0x14]
  6559ec:      	adrp	x0, 0x11ef000 <_ZL3NAN+0x620>
  6559f0:      	add	w1, w0, #0x6b0
  6559f4:      	mov	w0, #0xa                // =10
  6559f8:      	bl	0x8fc668 <_Z10Com_PrintfiPcz>
  6559fc:      	ldr	w0, [sp, #0x28]
  655a00:      	add	w0, w0, #0x8
  655a04:      	mov	w0, w0
  655a08:      	ldr	w0, [x0]
  655a0c:      	mov	w3, w0
  655a10:      	mov	w2, #0x0                // =0
  655a14:      	ldr	w1, [sp, #0x18]
  655a18:      	ldr	w0, [sp, #0x1c]
  655a1c:      	bl	0x5c1f04 <_Z26Cbuf_ExecuteBufferInternaljjP9itemDef_sPc>
  655a20:      	mov	w0, #0x1                // =1
  655a24:      	ldp	x29, x30, [sp], #0x30
  655a28:      	ret


0100b204 <_ZL29CL_ComInit_ExecStartupConfigsv>:
 100b204:      	stp	x29, x30, [sp, #-0x70]!
 100b208:      	mov	x29, sp
 100b20c:      	adrp	x0, 0x17aa000 <_ZL3NAN+0x540>
 100b210:      	add	w0, w0, #0x260
 100b214:      	bl	0x1008bec <CL_ConPrint>
 100b218:      	adrp	x0, 0x17aa000 <_ZL3NAN+0x540>
 100b21c:      	add	w1, w0, #0x298
 100b220:      	mov	w0, #0x0                // =0
 100b224:      	bl	0x8da0c4 <_Z12Cbuf_AddTextjPc>
 100b228:      	add	x4, sp, #0x28
 100b22c:      	adrp	x0, 0x1957000 <_GLOBAL_OFFSET_TABLE_+0x670>
 100b230:      	ldr	w0, [x0, #0xf48]
 100b234:      	add	w3, w0, #0x600
 100b238:      	adrp	x0, 0x17aa000 <_ZL3NAN+0x540>
 100b23c:      	add	w2, w0, #0x2b0
 100b240:      	mov	w1, #0x40               // =64
 100b244:      	mov	w0, w4
 100b248:      	bl	0xee86c8 <_Z11Com_sprintfPciS_z>
 100b24c:      	add	x0, sp, #0x28
 100b250:      	mov	w3, #-0x1               // =-1
 100b254:      	mov	w2, #0x0                // =0
 100b258:      	mov	w1, w0
 100b25c:      	mov	w0, #0x29               // =41
 100b260:      	bl	0x9649b4 <_Z19DB_FindXAssetHeaderiPcbi>
 100b264:      	str	w0, [sp, #0x20]
 100b268:      	ldr	w0, [sp, #0x20]
 100b26c:      	cmp	x0, #0x0
 100b270:      	b.eq	0x100b2b4 <_ZL29CL_ComInit_ExecStartupConfigsv+0xb0>
 100b274:      	add	x0, sp, #0x28
 100b278:      	mov	w2, w0
 100b27c:      	adrp	x0, 0x17aa000 <_ZL3NAN+0x540>
 100b280:      	add	w1, w0, #0x2d0
 100b284:      	mov	w0, #0xa                // =10
 100b288:      	bl	0x8fc668 <_Z10Com_PrintfiPcz>
 100b28c:      	add	x0, sp, #0x28
 100b290:      	mov	w1, w0
 100b294:      	adrp	x0, 0x17aa000 <_ZL3NAN+0x540>
 100b298:      	add	w0, w0, #0x308
 100b29c:      	bl	0xeed090 <_Z2vaPcz>
 100b2a0:      	mov	w0, w0
 100b2a4:      	mov	w1, w0
 100b2a8:      	mov	w0, #0x0                // =0
 100b2ac:      	bl	0x8da0c4 <_Z12Cbuf_AddTextjPc>
 100b2b0:      	b	0x100b2dc <_ZL29CL_ComInit_ExecStartupConfigsv+0xd8>
 100b2b4:      	add	x0, sp, #0x28
 100b2b8:      	mov	w2, w0
 100b2bc:      	adrp	x0, 0x17aa000 <_ZL3NAN+0x540>
 100b2c0:      	add	w1, w0, #0x318
 100b2c4:      	mov	w0, #0xa                // =10
 100b2c8:      	bl	0x8fc668 <_Z10Com_PrintfiPcz>
 100b2cc:      	adrp	x0, 0x17aa000 <_ZL3NAN+0x540>
 100b2d0:      	add	w1, w0, #0x368
 100b2d4:      	mov	w0, #0x0                // =0
 100b2d8:      	bl	0x8da0c4 <_Z12Cbuf_AddTextjPc>
 100b2dc:      	adrp	x0, 0x17aa000 <_ZL3NAN+0x540>
 100b2e0:      	add	w1, w0, #0x388
 100b2e4:      	mov	w0, #0x0                // =0
 100b2e8:      	bl	0x8da0c4 <_Z12Cbuf_AddTextjPc>
 100b2ec:      	adrp	x0, 0x17aa000 <_ZL3NAN+0x540>
 100b2f0:      	add	w1, w0, #0x3a0
 100b2f4:      	mov	w0, #0x0                // =0
 100b2f8:      	bl	0x8da0c4 <_Z12Cbuf_AddTextjPc>
 100b2fc:      	bl	0x100b09c <_ZL38CL_ComInit_ArchiveHardwareProfileDvarsv>
 100b300:      	bl	0x102b76c <CL_UserConfigName>
 100b304:      	mov	w0, w0
 100b308:      	mov	w1, w0
 100b30c:      	adrp	x0, 0x17aa000 <_ZL3NAN+0x540>
 100b310:      	add	w0, w0, #0x308
 100b314:      	bl	0xeed090 <_Z2vaPcz>
 100b318:      	mov	w0, w0
 100b31c:      	mov	w1, w0
 100b320:      	mov	w0, #0x0                // =0
 100b324:      	bl	0x8da0c4 <_Z12Cbuf_AddTextjPc>
 100b328:      	adrp	x0, 0x17aa000 <_ZL3NAN+0x540>
 100b32c:      	add	w0, w0, #0x3b8
 100b330:      	bl	0x1008bec <CL_ConPrint>
 100b334:      	bl	0x100ad48 <_ZL22CL_ComInit_CbufExecutev>
 100b338:      	adrp	x0, 0x195c000 <_GLOBAL_OFFSET_TABLE_+0x5670>
 100b33c:      	ldr	w0, [x0, #0x66c]
 100b340:      	ldr	w0, [x0]
 100b344:      	mov	w1, #0x0                // =0
 100b348:      	bl	0x9ad5ac <_Z12Dvar_SetBoolP6dvar_tb>
 100b34c:      	adrp	x0, 0x195c000 <_GLOBAL_OFFSET_TABLE_+0x5670>
 100b350:      	ldr	w0, [x0, #0xf4c]
 100b354:      	ldr	w0, [x0]
 100b358:      	str	w0, [sp, #0x10]
 100b35c:      	adrp	x0, 0x195c000 <_GLOBAL_OFFSET_TABLE_+0x5670>
 100b360:      	ldr	w0, [x0, #0x70c]
 100b364:      	ldr	w0, [x0]
 100b368:      	str	w0, [sp, #0x14]
 100b36c:      	adrp	x0, 0x195b000 <_GLOBAL_OFFSET_TABLE_+0x4670>
 100b370:      	ldr	w0, [x0, #0xa98]
 100b374:      	ldr	w0, [x0]
 100b378:      	str	w0, [sp, #0x18]
 100b37c:      	str	wzr, [sp, #0x6c]
 100b380:      	b	0x100b424 <_ZL29CL_ComInit_ExecStartupConfigsv+0x220>
 100b384:      	ldr	w0, [sp, #0x6c]
 100b388:      	lsl	w0, w0, #2
 100b38c:      	sxtw	x0, w0
 100b390:      	add	x1, sp, #0x10
 100b394:      	ldr	w0, [x1, x0]
 100b398:      	cmp	x0, #0x0
 100b39c:      	b.eq	0x100b3d0 <_ZL29CL_ComInit_ExecStartupConfigsv+0x1cc>
 100b3a0:      	ldr	w0, [sp, #0x6c]
 100b3a4:      	lsl	w0, w0, #2
 100b3a8:      	sxtw	x0, w0
 100b3ac:      	add	x1, sp, #0x10
 100b3b0:      	ldr	w0, [x1, x0]
 100b3b4:      	bl	0x9acd08 <_Z20Dvar_HasLatchedValueP6dvar_t>
 100b3b8:      	and	w0, w0, #0xff
 100b3bc:      	and	w0, w0, #0x1
 100b3c0:      	cmp	w0, #0x0
 100b3c4:      	b.eq	0x100b3d0 <_ZL29CL_ComInit_ExecStartupConfigsv+0x1cc>
 100b3c8:      	mov	w0, #0x1                // =1
 100b3cc:      	b	0x100b3d4 <_ZL29CL_ComInit_ExecStartupConfigsv+0x1d0>
 100b3d0:      	mov	w0, #0x0                // =0
 100b3d4:      	and	w0, w0, #0x1
 100b3d8:      	cmp	w0, #0x0
 100b3dc:      	b.eq	0x100b418 <_ZL29CL_ComInit_ExecStartupConfigsv+0x214>
 100b3e0:      	ldr	w0, [sp, #0x6c]
 100b3e4:      	lsl	w0, w0, #2
 100b3e8:      	sxtw	x0, w0
 100b3ec:      	add	x1, sp, #0x10
 100b3f0:      	ldr	w4, [x1, x0]
 100b3f4:      	ldr	w0, [sp, #0x6c]
 100b3f8:      	lsl	w0, w0, #2
 100b3fc:      	sxtw	x0, w0
 100b400:      	add	x1, sp, #0x10
 100b404:      	ldr	w0, [x1, x0]
 100b408:      	mov	w3, #0x0                // =0
 100b40c:      	ldp	x1, x2, [x0, #0x28]
 100b410:      	mov	w0, w4
 100b414:      	bl	0x6f34b0 <_Z15Dvar_SetVariantP6dvar_t9DvarValuei>
 100b418:      	ldr	w0, [sp, #0x6c]
 100b41c:      	add	w0, w0, #0x1
 100b420:      	str	w0, [sp, #0x6c]
 100b424:      	ldr	w0, [sp, #0x6c]
 100b428:      	cmp	w0, #0x2
 100b42c:      	b.le	0x100b384 <_ZL29CL_ComInit_ExecStartupConfigsv+0x180>
 100b430:      	nop
 100b434:      	nop
 100b438:      	ldp	x29, x30, [sp], #0x70
 100b43c:      	ret


008fac30 <_Z22Com_ExecStartupConfigsjPc>:
  8fac30:      	stp	x29, x30, [sp, #-0x30]!
  8fac34:      	mov	x29, sp
  8fac38:      	str	w0, [sp, #0x1c]
  8fac3c:      	str	w1, [sp, #0x18]
  8fac40:      	adrp	x0, 0x1215000 <_ZL3NAN+0xd0>
  8fac44:      	add	w1, w0, #0x720
  8fac48:      	ldr	w0, [sp, #0x1c]
  8fac4c:      	bl	0x8da0c4 <_Z12Cbuf_AddTextjPc>
  8fac50:      	ldr	w0, [sp, #0x18]
  8fac54:      	cmp	w0, #0x0
  8fac58:      	b.eq	0x8fac7c <_Z22Com_ExecStartupConfigsjPc+0x4c>
  8fac5c:      	ldr	w1, [sp, #0x18]
  8fac60:      	adrp	x0, 0x1215000 <_ZL3NAN+0xd0>
  8fac64:      	add	w0, w0, #0x740
  8fac68:      	bl	0xeed090 <_Z2vaPcz>
  8fac6c:      	str	w0, [sp, #0x28]
  8fac70:      	ldr	w1, [sp, #0x28]
  8fac74:      	ldr	w0, [sp, #0x1c]
  8fac78:      	bl	0x8da0c4 <_Z12Cbuf_AddTextjPc>
  8fac7c:      	adrp	x2, 0x195e000 <_GLOBAL_OFFSET_TABLE_+0x7670>
  8fac80:      	ldr	w2, [x2, #0x88]
  8fac84:      	ldr	w1, [sp, #0x1c]
  8fac88:      	mov	w0, w1
  8fac8c:      	lsl	w0, w0, #1
  8fac90:      	add	w0, w0, w1
  8fac94:      	lsl	w0, w0, #3
  8fac98:      	sxtw	x0, w0
  8fac9c:      	add	x0, x2, x0
  8faca0:      	ldr	w0, [x0, #0x4]
  8faca4:      	ldr	w1, [sp, #0x1c]
  8faca8:      	cmp	w1, w0
  8facac:      	b.ne	0x8face0 <_Z22Com_ExecStartupConfigsjPc+0xb0>
  8facb0:      	adrp	x2, 0x195e000 <_GLOBAL_OFFSET_TABLE_+0x7670>
  8facb4:      	ldr	w2, [x2, #0x88]
  8facb8:      	ldr	w1, [sp, #0x1c]
  8facbc:      	mov	w0, w1
  8facc0:      	lsl	w0, w0, #1
  8facc4:      	add	w0, w0, w1
  8facc8:      	lsl	w0, w0, #3
  8faccc:      	sxtw	x0, w0
  8facd0:      	add	x0, x2, x0
  8facd4:      	ldr	w0, [x0, #0x8]
  8facd8:      	str	w0, [sp, #0x2c]
  8facdc:      	b	0x8face8 <_Z22Com_ExecStartupConfigsjPc+0xb8>
  8face0:      	mov	w0, #-0x1               // =-1
  8face4:      	str	w0, [sp, #0x2c]
  8face8:      	adrp	x1, 0x195c000 <_GLOBAL_OFFSET_TABLE_+0x5670>
  8facec:      	ldr	w1, [x1, #0xab8]
  8facf0:      	ldrsw	x0, [sp, #0x1c]
  8facf4:      	mov	w2, #0x1                // =1
  8facf8:      	strb	w2, [x1, x0]
  8facfc:      	ldr	w1, [sp, #0x2c]
  8fad00:      	ldr	w0, [sp, #0x1c]
  8fad04:      	bl	0x5c2c24 <_Z20Cbuf_ExecuteInternaljj>
  8fad08:      	adrp	x1, 0x195c000 <_GLOBAL_OFFSET_TABLE_+0x5670>
  8fad0c:      	ldr	w1, [x1, #0xab8]
  8fad10:      	ldrsw	x0, [sp, #0x1c]
  8fad14:      	strb	wzr, [x1, x0]
  8fad18:      	bl	0x8db5e4 <_Z15Cbuf_SV_Executev>
  8fad1c:      	bl	0x8fd4f8 <_Z12Com_SafeModev>
  8fad20:      	str	w0, [sp, #0x24]
  8fad24:      	ldr	w0, [sp, #0x24]
  8fad28:      	cmp	w0, #0x0
  8fad2c:      	b.eq	0x8fad40 <_Z22Com_ExecStartupConfigsjPc+0x110>
  8fad30:      	adrp	x0, 0x1215000 <_ZL3NAN+0xd0>
  8fad34:      	add	w1, w0, #0x750
  8fad38:      	ldr	w0, [sp, #0x1c]
  8fad3c:      	bl	0x8da0c4 <_Z12Cbuf_AddTextjPc>
  8fad40:      	adrp	x2, 0x195e000 <_GLOBAL_OFFSET_TABLE_+0x7670>
  8fad44:      	ldr	w2, [x2, #0x88]
  8fad48:      	ldr	w1, [sp, #0x1c]
  8fad4c:      	mov	w0, w1
  8fad50:      	lsl	w0, w0, #1
  8fad54:      	add	w0, w0, w1
  8fad58:      	lsl	w0, w0, #3
  8fad5c:      	sxtw	x0, w0
  8fad60:      	add	x0, x2, x0
  8fad64:      	ldr	w0, [x0, #0x4]
  8fad68:      	ldr	w1, [sp, #0x1c]
  8fad6c:      	cmp	w1, w0
  8fad70:      	b.ne	0x8fada4 <_Z22Com_ExecStartupConfigsjPc+0x174>
  8fad74:      	adrp	x2, 0x195e000 <_GLOBAL_OFFSET_TABLE_+0x7670>
  8fad78:      	ldr	w2, [x2, #0x88]
  8fad7c:      	ldr	w1, [sp, #0x1c]
  8fad80:      	mov	w0, w1
  8fad84:      	lsl	w0, w0, #1
  8fad88:      	add	w0, w0, w1
  8fad8c:      	lsl	w0, w0, #3
  8fad90:      	sxtw	x0, w0
  8fad94:      	add	x0, x2, x0
  8fad98:      	ldr	w0, [x0, #0x8]
  8fad9c:      	str	w0, [sp, #0x2c]
  8fada0:      	b	0x8fadac <_Z22Com_ExecStartupConfigsjPc+0x17c>
  8fada4:      	mov	w0, #-0x1               // =-1
  8fada8:      	str	w0, [sp, #0x2c]
  8fadac:      	adrp	x1, 0x195c000 <_GLOBAL_OFFSET_TABLE_+0x5670>
  8fadb0:      	ldr	w1, [x1, #0xab8]
  8fadb4:      	ldrsw	x0, [sp, #0x1c]
  8fadb8:      	mov	w2, #0x1                // =1
  8fadbc:      	strb	w2, [x1, x0]
  8fadc0:      	ldr	w1, [sp, #0x2c]
  8fadc4:      	ldr	w0, [sp, #0x1c]
  8fadc8:      	bl	0x5c2c24 <_Z20Cbuf_ExecuteInternaljj>
  8fadcc:      	adrp	x1, 0x195c000 <_GLOBAL_OFFSET_TABLE_+0x5670>
  8fadd0:      	ldr	w1, [x1, #0xab8]
  8fadd4:      	ldrsw	x0, [sp, #0x1c]
  8fadd8:      	strb	wzr, [x1, x0]
  8faddc:      	bl	0x8db5e4 <_Z15Cbuf_SV_Executev>
  8fade0:      	nop
  8fade4:      	ldp	x29, x30, [sp], #0x30
  8fade8:      	ret


# FS_Startup excerpt (players search dir)
  8e5fe8:      	adrp	x0, 0x1214000 <_ZL3NAN+0xa8>
  8e5fec:      	add	w1, w0, #0x748
  8e5ff0:      	ldr	w0, [sp, #0x34]
  8e5ff4:      	bl	0x714acc <_Z28FS_AddLocalizedGameDirectoryPcS_>
  8e5ff8:      	ldr	w0, [sp, #0x34]
  8e5ffc:      	ldrsb	w0, [x0]
  8e6000:      	cmp	w0, #0x0
  8e6004:      	b.eq	0x8e6010 <_Z10FS_StartupPc+0x534>
  8e6008:      	mov	w0, #0x1                // =1
  8e600c:      	b	0x8e6014 <_Z10FS_StartupPc+0x538>
  8e6010:      	mov	w0, #0x0                // =0
  8e6014:      	and	w0, w0, #0x1
  8e6018:      	cmp	w0, #0x0
  8e601c:      	b.eq	0x8e6050 <_Z10FS_StartupPc+0x574>
  8e6020:      	mov	w3, #0x0                // =0
  8e6024:      	mov	w2, #0x0                // =0
  8e6028:      	adrp	x0, 0x1214000 <_ZL3NAN+0xa8>
  8e602c:      	add	w1, w0, #0x750
  8e6030:      	ldr	w0, [sp, #0x34]
  8e6034:      	bl	0x714424 <_Z19FS_AddGameDirectoryPcS_ii>
  8e6038:      	mov	w3, #0x0                // =0
  8e603c:      	mov	w2, #0x0                // =0
  8e6040:      	adrp	x0, 0x1214000 <_ZL3NAN+0xa8>
  8e6044:      	add	w1, w0, #0x758
  8e6048:      	ldr	w0, [sp, #0x34]
  8e604c:      	bl	0x714424 <_Z19FS_AddGameDirectoryPcS_ii>
  8e6050:      	mov	w3, #0x0                // =0
  8e6054:      	mov	w2, #0x0                // =0
  8e6058:      	adrp	x0, 0x1214000 <_ZL3NAN+0xa8>
  8e605c:      	add	w1, w0, #0x760
  8e6060:      	ldr	w0, [sp, #0x34]
  8e6064:      	bl	0x714424 <_Z19FS_AddGameDirectoryPcS_ii>
  8e6068:      	ldr	w0, [sp, #0x34]

# CL_ComInit_TryBody excerpt (gamesettings exec)
 100bbf8:      	bl	0x1008bec <CL_ConPrint>
 100bbfc:      	adrp	x0, 0x195b000 <_GLOBAL_OFFSET_TABLE_+0x4670>
 100bc00:      	ldr	w0, [x0, #0x5d4]
 100bc04:      	ldr	w0, [x0]
 100bc08:      	and	w0, w0, #0xff
 100bc0c:      	and	w0, w0, #0x10
 100bc10:      	cmp	w0, #0x0
 100bc14:      	b.ne	0x100bc28 <_ZL18CL_ComInit_TryBodyv+0x7e8>
 100bc18:      	adrp	x0, 0x17aa000 <_ZL3NAN+0x540>
 100bc1c:      	add	w0, w0, #0xd18
 100bc20:      	mov	w0, w0
 100bc24:      	b	0x100bc34 <_ZL18CL_ComInit_TryBodyv+0x7f4>
 100bc28:      	adrp	x0, 0x17aa000 <_ZL3NAN+0x540>
 100bc2c:      	add	w0, w0, #0xd40
 100bc30:      	mov	w0, w0
 100bc34:      	mov	w1, w0
 100bc38:      	mov	w0, #0x0                // =0
 100bc3c:      	bl	0x8da0c4 <_Z12Cbuf_AddTextjPc>
 100bc40:      	bl	0x100ad48 <_ZL22CL_ComInit_CbufExecutev>

# DB_FindXAssetHeader excerpt: rawfile (0x29) miss returns a null header
  9650c8:      	ldr	w0, [sp, #0x2c]
  9650cc:      	cmp	w0, #0x2c
  9650d0:      	b.eq	0x965110 <_Z19DB_FindXAssetHeaderiPcbi+0x75c>
  9650d4:      	ldr	w0, [sp, #0x2c]
  9650d8:      	cmp	w0, #0x2c
  9650dc:      	b.gt	0x965144 <_Z19DB_FindXAssetHeaderiPcbi+0x790>
  9650e0:      	ldr	w0, [sp, #0x2c]
  9650e4:      	cmp	w0, #0x29
  9650e8:      	b.eq	0x965110 <_Z19DB_FindXAssetHeaderiPcbi+0x75c>
  9650ec:      	ldr	w0, [sp, #0x2c]
  9650f0:      	cmp	w0, #0x29
  9650f4:      	b.gt	0x965144 <_Z19DB_FindXAssetHeaderiPcbi+0x790>
  9650f8:      	ldr	w0, [sp, #0x2c]
  9650fc:      	cmp	w0, #0x18
  965100:      	b.eq	0x965110 <_Z19DB_FindXAssetHeaderiPcbi+0x75c>
  965104:      	ldr	w0, [sp, #0x2c]
  965108:      	cmp	w0, #0x1e
  96510c:      	b.ne	0x965144 <_Z19DB_FindXAssetHeaderiPcbi+0x790>
  965110:      	adrp	x0, 0x1961000 <_GLOBAL_OFFSET_TABLE_+0xa670>
  965114:      	ldr	w0, [x0, #0x824]
  965118:      	add	w0, w0, #0x648
  96511c:      	mov	w0, w0
  965120:      	str	w0, [sp, #0xd4]
  965124:      	add	x0, sp, #0xd4
  965128:      	bl	0x2ff5b4 <_Z14ghidra_bitcastIP27_RTL_CRITICAL_SECTION__alt1P21_RTL_CRITICAL_SECTIONET_RKT0_>
  96512c:      	mov	w0, w0
  965130:      	bl	0x1195898 <LeaveCriticalSection>
  965134:      	str	wzr, [sp, #0xd8]
  965138:      	add	x0, sp, #0xd8
  96513c:      	bl	0x6a4498 <_Z14ghidra_bitcastI12XAssetHeaderP12XModelPiecesET_RKT0_>
  965140:      	b	0x965518 <_Z19DB_FindXAssetHeaderiPcbi+0xb64>

# Com_Init_Try_Block_Function -> Com_ExecStartupConfigs (WinMain path)
  65ccc4:      	adrp	x0, 0x11f0000 <_ZL3NAN+0x130>
  65ccc8:      	add	w0, w0, #0xa0
  65cccc:      	bl	0xeed090 <_Z2vaPcz>
  65ccd0:      	str	w0, [sp, #0x4c8]
  65ccd4:      	b	0x65ccdc <_Z27Com_Init_Try_Block_FunctionPc+0x2e4>
  65ccd8:      	str	wzr, [sp, #0x4c8]
  65ccdc:      	ldr	w1, [sp, #0x4c8]
  65cce0:      	mov	w0, #0x0                // =0
  65cce4:      	bl	0x8fac30 <_Z22Com_ExecStartupConfigsjPc>

# nx_guest_start (ELF entry 0x118817c) -> CL_Main
 1188350:      	bl	0x1008658 <CL_Main>
# CL_Main -> CL_ComInit
 1008848:      	bl	0x100c7e8 <CL_ComInit>
# CL_ComInit -> CL_ComInit_TryBody
 100c83c:      	bl	0x100b440 <_ZL18CL_ComInit_TryBodyv>
# TryBody -> CL_ComInit_ExecStartupConfigs
 100b708:      	bl	0x100b204 <_ZL29CL_ComInit_ExecStartupConfigsv>
