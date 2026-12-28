; King of the Monsters 2 - The Next Thing, sound program (039-m1.m1), Z80. Written by tools/gen_m1.py: do not edit, change m1/names.csv.
; "not referenced": code that nothing in the program reaches.
	org 0
; Reset [C] start of the program
Reset:
	di	; 0000
	jp Driver_Init	; 0001
	defb 000h,000h,000h,000h	; 0004
; Rst08_Wait [C] short wait after a chip address write
Rst08_Wait:
	jp loc_17B7	; 0008
	defb 000h,000h,000h,000h,000h	; 000B
; Rst10_Wait [C] wait after a chip data write
Rst10_Wait:
	jp loc_17B8	; 0010
	defb 000h,07bh,085h,000h,000h	; 0013
	jp Ym_WriteA	; 0018
	defb 0c9h,000h,000h,000h,000h	; 001B
	jp Ym_WriteB	; 0020
	defb 000h,000h,000h,000h,000h	; 0023
	jp SystemCommand	; 0028
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 002B
; Irq_Entry [C] YM2610 timer interrupt: runs the music
Irq_Entry:
	di	; 0038
	jp loc_204A	; 0039
	defb 000h,000h	; 003C
; DriverVersion [C] text: Ver 3.0 by MAKOTO.04/03/10 to SK
DriverVersion:
	defb 056h,065h,072h,020h,033h,02eh,030h,020h,062h,079h,020h,04dh,041h,04bh,04fh,054h	; 003E
	defb 04fh,02eh,030h,034h,02fh,030h,033h,02fh,031h,030h,020h,074h,06fh,020h,053h,04bh	; 004E
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 005E
; Nmi_Command [C] a byte from the 68000: $01, $03 and $10 act at once, $00 is ignored, the others go to the queue at $FE4C
Nmi_Command:
	push af	; 0066
	push bc	; 0067
	push de	; 0068
	push hl	; 0069
	in a,(000h)	; 006A
	ld b,a	; 006C
	cp 001h	; 006D
	jp z,loc_0C18	; 006F
	cp 003h	; 0072
	jp z,loc_0C27	; 0074
	cp 010h	; 0077
	jp z,loc_0C36	; 0079
	or a	; 007C
	jp z,loc_009A	; 007D
	ld a,(0fef4h)	; 0080
	and 03fh	; 0083
	ld e,a	; 0085
	ld d,000h	; 0086
	ld hl,0fe4ch	; 0088
	add hl,de	; 008B
	ld (hl),b	; 008C
	ld hl,0fef4h	; 008D
	inc (hl)	; 0090
	ld a,(0feddh)	; 0091
	or 080h	; 0094
	out (00ch),a	; 0096
	out (000h),a	; 0098
loc_009A:
	pop hl	; 009A
	pop de	; 009B
	pop bc	; 009C
	pop af	; 009D
	retn	; 009E
	defb 000h,018h,0fdh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 00A0
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 00B0
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 00C0
; Driver_Init [C] clears the RAM, silences the chip, sets the timers
Driver_Init:
	ld sp,0fffch	; 00D0
	im 1	; 00D3
	xor a	; 00D5
	ld (0fedah),a	; 00D6
	ld (0f800h),a	; 00D9
	ld hl,0f800h	; 00DC
	ld de,0f801h	; 00DF
	ld bc,007ffh	; 00E2
	ldir	; 00E5
	call Queue_Clear	; 00E7
	ld a,0ffh	; 00EA
	ld (0fe30h),a	; 00EC
	ld (0fe34h),a	; 00EF
	ld (0fe35h),a	; 00F2
	ld a,003h	; 00F5
	ld (0fe29h),a	; 00F7
	call Fm_AllOff	; 00FA
	call loc_0A81	; 00FD
	call Ssg_AllOff	; 0100
	ld a,001h	; 0103
	out (0c0h),a	; 0105
	ld de,02730h	; 0107
	call Ym_WriteA	; 010A
	ld de,01001h	; 010D
	call Ym_WriteA	; 0110
	ld de,01c00h	; 0113
	call Ym_WriteA	; 0116
	xor a	; 0119
	ld (0fed9h),a	; 011A
	ld (0fc36h),a	; 011D
	ld (0fe33h),a	; 0120
	ld (0fe2dh),a	; 0123
	ld (0fe2ch),a	; 0126
	ld a,003h	; 0129
	call loc_2AA0	; 012B
	ld a,00ah	; 012E
	ld (0fe22h),a	; 0130
	call Bank_SetDefault	; 0133
	call loc_178D	; 0136
	out (008h),a	; 0139
; Main_Loop [C] takes the next byte of the queue
Main_Loop:
	ei	; 013B
	ld a,(0fef4h)	; 013C
	ld b,a	; 013F
	ld a,(0fef3h)	; 0140
	cp b	; 0143
	jr z,Main_Loop	; 0144
	ld hl,0fef3h	; 0146
	inc (hl)	; 0149
	and 03fh	; 014A
	ld e,a	; 014C
	ld d,000h	; 014D
	ld hl,0fe4ch	; 014F
	add hl,de	; 0152
	ld a,(hl)	; 0153
	ld (hl),000h	; 0154
	or a	; 0156
	call nz,loc_016D	; 0157
	ei	; 015A
	ld a,(0fed9h)	; 015B
	or a	; 015E
	jr z,Main_Loop	; 015F
	ld a,r	; 0161
	ld (0feddh),a	; 0163
	or 080h	; 0166
	out (00ch),a	; 0168
	jp Main_Loop	; 016A
loc_016D:
	ld (0fe3dh),a	; 016D
	jr Command_Dispatch	; 0170
	defb 0fbh,0c9h	; 0172
; Bank_SetDefault [C] the four ROM windows in their first position
Bank_SetDefault:
	ld a,01eh	; 0174
	in a,(008h)	; 0176
	ld a,00eh	; 0178
	in a,(009h)	; 017A
	ld a,006h	; 017C
	in a,(00ah)	; 017E
	ld a,002h	; 0180
	in a,(00bh)	; 0182
	ret	; 0184
; Command_Dispatch [C] reads the kind of the code in CommandKinds
Command_Dispatch:
	ld e,a	; 0185
	ld d,000h	; 0186
	ld hl,CommandKinds	; 0188
	add hl,de	; 018B
	ld a,(hl)	; 018C
	ld (0fe3fh),a	; 018D
	ld a,(0fe3fh)	; 0190
	or a	; 0193
	ret z	; 0194
	cp 001h	; 0195
	jp z,SystemCommand	; 0197
	cp 002h	; 019A
	jp z,loc_01B6	; 019C
	cp 003h	; 019F
	jp z,PlayEffectSingle	; 01A1
	cp 004h	; 01A4
	jp z,PlayVoiceB	; 01A6
	cp 005h	; 01A9
	jp z,PlaySsgEffect	; 01AB
	xor a	; 01AE
	ld (0fe3fh),a	; 01AF
	ld (0fe3dh),a	; 01B2
	ret	; 01B5
loc_01B6:
	xor a	; 01B6
	ld (0fe27h),a	; 01B7
	jp PlayMusic	; 01BA
; Queue_Clear [C] empties the command queue
Queue_Clear:
	push hl	; 01BD
	ld hl,0fef4h	; 01BE
	ld (hl),000h	; 01C1
	ld hl,0fef3h	; 01C3
	ld (hl),000h	; 01C6
	ld hl,0fe4ch	; 01C8
	ld b,080h	; 01CB
loc_01CD:
	ld (hl),000h	; 01CD
	inc hl	; 01CF
	djnz loc_01CD	; 01D0
	ld hl,0fe4ah	; 01D2
	ld (hl),000h	; 01D5
	ld hl,0fe4bh	; 01D7
	ld (hl),000h	; 01DA
	pop hl	; 01DC
	ret	; 01DD
; Queue_WaitByte [C] waits for the second byte of a two-byte code
Queue_WaitByte:
	ld a,(0fef4h)	; 01DE
	ld b,a	; 01E1
	ld a,(0fef3h)	; 01E2
	cp b	; 01E5
	jr z,Queue_WaitByte	; 01E6
	ld hl,0fef3h	; 01E8
	inc (hl)	; 01EB
	and 03fh	; 01EC
	ld d,000h	; 01EE
	ld e,a	; 01F0
	ld hl,0fe4ch	; 01F1
	add hl,de	; 01F4
	ld a,(hl)	; 01F5
	ld (hl),000h	; 01F6
	ld (0fe3dh),a	; 01F8
	ret	; 01FB
; PlayEffectSingle [C] codes $C0 to $F9: ADPCM-A effect
PlayEffectSingle:
	di	; 01FC
	ld a,(0fe3dh)	; 01FD
	ld (0fe3eh),a	; 0200
	call loc_038A	; 0203
; PlayEffectBank18 [C] A = number in EffectBank18
PlayEffectBank18:
	ld e,a	; 0206
	ex af,af'	; 0207
	ld a,e	; 0208
	ex af,af'	; 0209
	push bc	; 020A
	ld a,(OverrideCode)	; 020B
	ld b,a	; 020E
	ld a,(0fe3eh)	; 020F
	cp b	; 0212
	pop bc	; 0213
	jr z,loc_021B	; 0214
	ld a,(0fe35h)	; 0216
	or a	; 0219
	ret nz	; 021A
loc_021B:
	ld a,e	; 021B
	cp 0d0h	; 021C
	jp nc,PlayEffectSequence	; 021E
	call EffectBank18_Get	; 0221
	push af	; 0224
	xor a	; 0225
	ld (0ff28h),a	; 0226
	pop af	; 0229
	call EffectChannel_Find	; 022A
	ret c	; 022D
	jp loc_0254	; 022E
; PlayEffectBank1A [C] A = number in EffectBank1A
PlayEffectBank1A:
	ld e,a	; 0231
	ex af,af'	; 0232
	ld a,e	; 0233
	ex af,af'	; 0234
	push bc	; 0235
	ld a,(OverrideCode)	; 0236
	ld b,a	; 0239
	ld a,(0fe3eh)	; 023A
	cp b	; 023D
	pop bc	; 023E
	jr z,loc_0246	; 023F
	ld a,(0fe35h)	; 0241
	or a	; 0244
	ret nz	; 0245
loc_0246:
	call EffectBank1A_Get	; 0246
	push af	; 0249
	ld a,001h	; 024A
	ld (0ff28h),a	; 024C
	pop af	; 024F
	call EffectChannel_Find	; 0250
	ret c	; 0253
loc_0254:
	sub 008h	; 0254
	ld c,a	; 0256
	ld b,008h	; 0257
	add a,b	; 0259
	ld d,a	; 025A
	ld e,(ix+10)	; 025B
	call Ym_WriteB	; 025E
	ld a,c	; 0261
loc_0262:
	ld hl,ChannelBits	; 0262
	ld e,a	; 0265
	ld d,000h	; 0266
	add hl,de	; 0268
	ld e,(hl)	; 0269
	ld b,e	; 026A
	ex af,af'	; 026B
	ld a,080h	; 026C
	or e	; 026E
	ld d,000h	; 026F
	ld e,a	; 0271
	call Ym_WriteB	; 0272
	ex af,af'	; 0275
	ld d,01ch	; 0276
	ld e,b	; 0278
	call Ym_WriteA	; 0279
	ld de,01c00h	; 027C
	call Ym_WriteA	; 027F
	ld c,a	; 0282
	call loc_037A	; 0283
	ld a,(ix+5)	; 0286
	ld (hl),a	; 0289
	or a	; 028A
	jr z,loc_02B5	; 028B
	ld a,c	; 028D
	push bc	; 028E
	inc hl	; 028F
	ld e,(ix+6)	; 0290
	ld (hl),e	; 0293
	inc hl	; 0294
	ld e,(ix+7)	; 0295
	ld (hl),e	; 0298
	inc hl	; 0299
	ld c,(ix+8)	; 029A
	ld (hl),c	; 029D
	inc hl	; 029E
	ld b,(ix+9)	; 029F
	ld (hl),b	; 02A2
	inc hl	; 02A3
	ld e,(ix+3)	; 02A4
	ld (hl),e	; 02A7
	inc hl	; 02A8
	ld e,(ix+4)	; 02A9
	ld (hl),e	; 02AC
	ld l,(ix+1)	; 02AD
	ld h,(ix+2)	; 02B0
	jr loc_02C3	; 02B3
loc_02B5:
	ld a,c	; 02B5
	push bc	; 02B6
	ld l,(ix+1)	; 02B7
	ld h,(ix+2)	; 02BA
	ld c,(ix+3)	; 02BD
	ld b,(ix+4)	; 02C0
loc_02C3:
	call AdpcmA_SetAddresses	; 02C3
	ld a,(0fe2ch)	; 02C6
	or a	; 02C9
	jr nz,loc_02D2	; 02CA
	ld de,0013fh	; 02CC
	call Ym_WriteB	; 02CF
loc_02D2:
	pop bc	; 02D2
	ld d,000h	; 02D3
	ld e,b	; 02D5
	call Ym_WriteB	; 02D6
	ret	; 02D9
; AdpcmA_SetAddresses [C] start and end registers of one channel
AdpcmA_SetAddresses:
	ld e,010h	; 02DA
	add a,e	; 02DC
	ld d,a	; 02DD
	ld e,l	; 02DE
	call Ym_WriteB	; 02DF
	add a,008h	; 02E2
	ld d,a	; 02E4
	ld e,h	; 02E5
	call Ym_WriteB	; 02E6
	add a,008h	; 02E9
	ld d,a	; 02EB
	ld e,c	; 02EC
	call Ym_WriteB	; 02ED
	add a,008h	; 02F0
	ld d,a	; 02F2
	ld e,b	; 02F3
	call Ym_WriteB	; 02F4
	ret	; 02F7
	di	; 02F8 not referenced
	sub 008h	; 02F9 not referenced
	ld b,a	; 02FB not referenced
loc_02FC:
	di	; 02FC
	ld a,b	; 02FD
	ld hl,ChannelBits	; 02FE
	ld e,b	; 0301
	ld d,000h	; 0302
	add hl,de	; 0304
	ld c,(hl)	; 0305
	ld d,01ch	; 0306
	ld e,c	; 0308
	call Ym_WriteA	; 0309
	ld de,01c00h	; 030C
	call Ym_WriteA	; 030F
	push bc	; 0312
	call loc_037A	; 0313
	xor a	; 0316
	or (hl)	; 0317
	jr z,loc_034D	; 0318
	ld a,0ffh	; 031A
	cp (hl)	; 031C
	jr z,loc_0322	; 031D
	dec (hl)	; 031F
	jr z,loc_0337	; 0320
loc_0322:
	ld a,b	; 0322
	inc hl	; 0323
	ld e,(hl)	; 0324
	inc hl	; 0325
	ld d,(hl)	; 0326
	inc hl	; 0327
	ld c,(hl)	; 0328
	inc hl	; 0329
	ld b,(hl)	; 032A
loc_032B:
	ex de,hl	; 032B
	call AdpcmA_SetAddresses	; 032C
	pop bc	; 032F
	ld d,000h	; 0330
	ld e,c	; 0332
	call Ym_WriteB	; 0333
	ret	; 0336
loc_0337:
	ld a,b	; 0337
	inc hl	; 0338
	inc hl	; 0339
	inc hl	; 033A
	ld e,(hl)	; 033B
	inc hl	; 033C
	ld d,(hl)	; 033D
	inc hl	; 033E
	ld c,(hl)	; 033F
	inc hl	; 0340
	ld b,(hl)	; 0341
	inc de	; 0342
	ld l,e	; 0343
	ld h,d	; 0344
	or a	; 0345
	sbc hl,bc	; 0346
	jr z,loc_032B	; 0348
	jp m,loc_032B	; 034A
loc_034D:
	pop bc	; 034D
	call loc_0352	; 034E
	ret	; 0351
loc_0352:
	ld a,b	; 0352
	call EffectSlot_Get	; 0353
	ret c	; 0356
	ld (ix+0),000h	; 0357
	ld (ix+2),000h	; 035B
	ret	; 035F
; EffectSlot_Get [C] IX = state of effect channel A
EffectSlot_Get:
	push de	; 0360
	sub 003h	; 0361
	jr c,loc_0378	; 0363
	ld l,a	; 0365
	ld h,000h	; 0366
	ld e,a	; 0368
	ld d,000h	; 0369
	add hl,hl	; 036B
	add hl,hl	; 036C
	add hl,hl	; 036D
	add hl,de	; 036E
	add hl,de	; 036F
	ld de,0fbech	; 0370
	add hl,de	; 0373
	push hl	; 0374
	pop ix	; 0375
	or a	; 0377
loc_0378:
	pop de	; 0378
	ret	; 0379
loc_037A:
	push bc	; 037A
	ld b,a	; 037B
	add a,a	; 037C
	add a,a	; 037D
	add a,b	; 037E
	add a,b	; 037F
	add a,b	; 0380
	ld e,a	; 0381
	ld d,000h	; 0382
	ld hl,0fc0ah	; 0384
	add hl,de	; 0387
	pop bc	; 0388
	ret	; 0389
loc_038A:
	sub 0c0h	; 038A
	ld e,a	; 038C
	ld d,000h	; 038D
	ld hl,EffectNumbers	; 038F
	add hl,de	; 0392
	ld a,(hl)	; 0393
	ret	; 0394
; EffectBank18_Get [C] E = number: IX = record of EffectBank18
EffectBank18_Get:
	push de	; 0395
	ld l,e	; 0396
	ld h,000h	; 0397
	ld d,000h	; 0399
	add hl,hl	; 039B
	add hl,hl	; 039C
	add hl,hl	; 039D
	add hl,de	; 039E
	add hl,de	; 039F
	add hl,de	; 03A0
	ld de,EffectBank18	; 03A1
	add hl,de	; 03A4
	push hl	; 03A5
	pop ix	; 03A6
	pop de	; 03A8
	ret	; 03A9
; EffectBank1A_Get [C] E = number: IX = record of EffectBank1A
EffectBank1A_Get:
	push de	; 03AA
	ld l,e	; 03AB
	ld h,000h	; 03AC
	ld d,000h	; 03AE
	add hl,hl	; 03B0
	add hl,hl	; 03B1
	add hl,hl	; 03B2
	add hl,de	; 03B3
	add hl,de	; 03B4
	add hl,de	; 03B5
	ld de,EffectBank1A	; 03B6
	add hl,de	; 03B9
	push hl	; 03BA
	pop ix	; 03BB
	pop de	; 03BD
	ret	; 03BE
; EffectChannel_Find [C] free channel among 4 to 6, else one with a lower priority; carry = none
EffectChannel_Find:
	push iy	; 03BF
	ld iy,0fbech	; 03C1
	ld de,0000ah	; 03C5
	ld bc,0030bh	; 03C8
loc_03CB:
	ld a,(iy+0)	; 03CB
	or a	; 03CE
	jr nz,loc_03D7	; 03CF
	ld a,(iy+7)	; 03D1
	or a	; 03D4
	jr z,loc_0408	; 03D5
loc_03D7:
	add iy,de	; 03D7
	inc c	; 03D9
	djnz loc_03CB	; 03DA
	ld iy,0fbech	; 03DC
	ld bc,0030bh	; 03E0
loc_03E3:
	ld a,(iy+0)	; 03E3
	or a	; 03E6
	jr z,loc_03F1	; 03E7
	ld a,(iy+2)	; 03E9
	cp (ix+0)	; 03EC
	jr c,loc_03FF	; 03EF
loc_03F1:
	ld a,(iy+7)	; 03F1
	or a	; 03F4
	jr z,loc_0408	; 03F5
	ld a,(iy+8)	; 03F7
	cp (ix+0)	; 03FA
	jr nc,loc_0408	; 03FD
loc_03FF:
	add iy,de	; 03FF
	inc c	; 0401
	djnz loc_03E3	; 0402
	pop iy	; 0404
	scf	; 0406
	ret	; 0407
loc_0408:
	ld (iy+7),000h	; 0408
	ld (iy+8),000h	; 040C
	ld a,(0ff28h)	; 0410
	ld (iy+9),a	; 0413
	ld (iy+0),0ffh	; 0416
	ld a,(ix+0)	; 041A
	ld (iy+2),a	; 041D
	ex af,af'	; 0420
	ld (iy+1),a	; 0421
	ex af,af'	; 0424
	ld a,c	; 0425
	pop iy	; 0426
	or a	; 0428
	ret	; 0429
; PlayEffectSequence [C] codes whose number is $D0 or more: small sequence instead of one sample
PlayEffectSequence:
	sub 0d0h	; 042A
	ld e,a	; 042C
	ld d,000h	; 042D
	ld hl,EffectSequenceTable	; 042F
	add hl,de	; 0432
	add hl,de	; 0433
	ld e,(hl)	; 0434
	inc hl	; 0435
	ld h,(hl)	; 0436
	ld l,e	; 0437
	push hl	; 0438
	pop ix	; 0439
	ld a,(0fe35h)	; 043B
	or a	; 043E
	ret nz	; 043F
	call loc_04AA	; 0440
	ret c	; 0443
	cp 00bh	; 0444
	jr z,loc_0450	; 0446
	cp 00ch	; 0448
	jr z,loc_0462	; 044A
	cp 00dh	; 044C
	jr z,loc_0474	; 044E
loc_0450:
	ld iy,0fdech	; 0450
	ld hl,0f947h	; 0454
	ld (hl),000h	; 0457
	ld hl,0fa77h	; 0459
	ld (hl),000h	; 045C
	ld a,00bh	; 045E
	jr loc_0484	; 0460
loc_0462:
	ld iy,0fdfch	; 0462
	ld hl,0f937h	; 0466
	ld (hl),000h	; 0469
	ld hl,0fa67h	; 046B
	ld (hl),000h	; 046E
	ld a,00ch	; 0470
	jr loc_0484	; 0472
loc_0474:
	ld iy,0fe0ch	; 0474
	ld hl,0f917h	; 0478
	ld (hl),000h	; 047B
	ld hl,0fa47h	; 047D
	ld (hl),000h	; 0480
	ld a,00dh	; 0482
loc_0484:
	ld b,007h	; 0484
	call loc_2A7C	; 0486
	ld (iy+0),000h	; 0489
	ld a,(ix+3)	; 048D
	or 0c0h	; 0490
	ld (iy+1),a	; 0492
	ld l,(ix+1)	; 0495
	ld h,(ix+2)	; 0498
	ld (iy+9),l	; 049B
	ld (iy+10),h	; 049E
	ld (iy+11),l	; 04A1
	ld (iy+12),h	; 04A4
	ret	; 04A7
	pop af	; 04A8 not referenced
	ret	; 04A9 not referenced
loc_04AA:
	push iy	; 04AA
	ld iy,0fbech	; 04AC
	ld de,0000ah	; 04B0
	ld bc,0030bh	; 04B3
loc_04B6:
	ld a,(iy+0)	; 04B6
	or a	; 04B9
	jr nz,loc_04C2	; 04BA
	ld a,(iy+7)	; 04BC
	or a	; 04BF
	jr z,loc_04F3	; 04C0
loc_04C2:
	add iy,de	; 04C2
	inc c	; 04C4
	djnz loc_04B6	; 04C5
	ld iy,0fbech	; 04C7
	ld bc,0030bh	; 04CB
loc_04CE:
	ld a,(iy+0)	; 04CE
	or a	; 04D1
	jr z,loc_04DC	; 04D2
	ld a,(iy+2)	; 04D4
	cp (ix+0)	; 04D7
	jr c,loc_04EA	; 04DA
loc_04DC:
	ld a,(iy+7)	; 04DC
	or a	; 04DF
	jr z,loc_04F3	; 04E0
	ld a,(iy+8)	; 04E2
	cp (ix+0)	; 04E5
	jr nc,loc_04F3	; 04E8
loc_04EA:
	add iy,de	; 04EA
	inc c	; 04EC
	djnz loc_04CE	; 04ED
	pop iy	; 04EF
	scf	; 04F1
	ret	; 04F2
loc_04F3:
	ld (iy+7),0ffh	; 04F3
	ld a,(ix+0)	; 04F7
	ld (iy+8),a	; 04FA
	ld (iy+0),000h	; 04FD
	push af	; 0501
	ld a,(0fe3dh)	; 0502
	ld (iy+1),a	; 0505
	pop af	; 0508
	ld (iy+2),000h	; 0509
	ld a,c	; 050D
	pop iy	; 050E
	or a	; 0510
	ret	; 0511
; PlayVoiceB [C] ADPCM-B sample from the 68000; no code reaches it in this game
PlayVoiceB:
	di	; 0512
	ld a,(0fe3dh)	; 0513
	ld (0fe3eh),a	; 0516
	call loc_081F	; 0519
loc_051C:
	cp 0d0h	; 051C
	jp nc,loc_0894	; 051E
	call VoiceBank19_Get	; 0521
	ld iy,0fcd3h	; 0524
	ld (iy+9),000h	; 0528
	jr loc_0539	; 052C
loc_052E:
	call loc_0808	; 052E
	ld iy,0fcd3h	; 0531
	ld (iy+9),001h	; 0535
loc_0539:
	ld e,a	; 0539
	push bc	; 053A
	xor a	; 053B
	ld (0fe44h),a	; 053C
	ld a,(OverrideCode)	; 053F
	ld b,a	; 0542
	ld a,(0fe3eh)	; 0543
	cp b	; 0546
	pop bc	; 0547
	jr z,loc_0551	; 0548
	ld a,(0fe35h)	; 054A
	or a	; 054D
	ret nz	; 054E
	jr loc_0556	; 054F
loc_0551:
	ld a,003h	; 0551
	ld (0fe44h),a	; 0553
loc_0556:
	ld a,(iy+0)	; 0556
	or a	; 0559
	jr z,loc_0563	; 055A
	ld a,(iy+2)	; 055C
	cp (ix+0)	; 055F
	ret c	; 0562
loc_0563:
	ld a,(0fc38h)	; 0563
	or a	; 0566
	jr z,loc_0570	; 0567
	ld a,(0fc39h)	; 0569
	cp (ix+0)	; 056C
	ret c	; 056F
loc_0570:
	xor a	; 0570
	ld (0fc38h),a	; 0571
	ld a,e	; 0574
	ld (iy+1),a	; 0575
	ld a,0ffh	; 0578
	ld (0fe33h),a	; 057A
	xor a	; 057D
	ld (0fc41h),a	; 057E
	ld (iy+0),0ffh	; 0581
	ld a,(ix+0)	; 0585
	ld (iy+2),a	; 0588
	ld iy,0fc83h	; 058B
	ld d,011h	; 058F
	ld a,(ix+14)	; 0591
	and 030h	; 0594
	rlca	; 0596
	rlca	; 0597
	ld e,a	; 0598
	ld (iy+1),e	; 0599
	call Ym_WriteA	; 059C
	ld d,01bh	; 059F
	ld e,(ix+12)	; 05A1
	ld (iy+11),e	; 05A4
	call Ym_WriteA	; 05A7
	ld b,e	; 05AA
	call loc_0835	; 05AB
	call loc_1E0F	; 05AE
	call loc_1FA2	; 05B1
	ld l,(ix+10)	; 05B4
	ld h,(ix+11)	; 05B7
	push af	; 05BA
	xor a	; 05BB
	out (0c0h),a	; 05BC
	ld de,01001h	; 05BE
	call Ym_WriteA	; 05C1
	ld a,001h	; 05C4
	out (0c0h),a	; 05C6
	pop af	; 05C8
	ld de,01c80h	; 05C9
	call Ym_WriteA	; 05CC
	ld de,01c00h	; 05CF
	ld (iy+12),e	; 05D2
	call Ym_WriteA	; 05D5
	ld de,01000h	; 05D8
	ld (iy+0),e	; 05DB
	call Ym_WriteA	; 05DE
	ld d,019h	; 05E1
	ld e,l	; 05E3
	ld (iy+9),e	; 05E4
	call Ym_WriteA	; 05E7
	ld d,01ah	; 05EA
	ld e,h	; 05EC
	ld (iy+10),e	; 05ED
	call Ym_WriteA	; 05F0
	ld (0fa8ah),hl	; 05F3
	ld d,012h	; 05F6
	ld l,(ix+1)	; 05F8
	ld (iy+2),l	; 05FB
	ld e,l	; 05FE
	call Ym_WriteA	; 05FF
	ld d,013h	; 0602
	ld h,(ix+2)	; 0604
	ld (iy+3),h	; 0607
	ld e,h	; 060A
	call Ym_WriteA	; 060B
	ld d,014h	; 060E
	ld c,(ix+3)	; 0610
	ld (iy+4),c	; 0613
	ld e,c	; 0616
	call Ym_WriteA	; 0617
	ld d,015h	; 061A
	ld b,(ix+4)	; 061C
	ld (iy+5),b	; 061F
	ld e,b	; 0622
	call Ym_WriteA	; 0623
	ld (0fc46h),bc	; 0626
	ld a,(ix+5)	; 062A
	or a	; 062D
	jr z,loc_064A	; 062E
	ld (0fc41h),a	; 0630
	ld e,(ix+6)	; 0633
	ld d,(ix+7)	; 0636
	ld (0fc42h),de	; 0639
	ld c,(ix+8)	; 063D
	ld b,(ix+9)	; 0640
	ld (0fc44h),bc	; 0643
	call loc_07C8	; 0647
loc_064A:
	ld de,01080h	; 064A
	ld (iy+0),e	; 064D
	call Ym_WriteA	; 0650
	ret	; 0653
loc_0654:
	ld de,01100h	; 0654
	call Ym_WriteA	; 0657
	ld de,01400h	; 065A
	call Ym_WriteA	; 065D
	ld de,01500h	; 0660
	call Ym_WriteA	; 0663
	push af	; 0666
	xor a	; 0667
	out (0c0h),a	; 0668
	ld de,01001h	; 066A
	call Ym_WriteA	; 066D
	ld a,001h	; 0670
	out (0c0h),a	; 0672
	pop af	; 0674
	ld de,01c80h	; 0675
	call Ym_WriteA	; 0678
	ld de,01c00h	; 067B
	ld (iy+12),e	; 067E
	call Ym_WriteA	; 0681
	ld de,01000h	; 0684
	ld (iy+0),e	; 0687
	call Ym_WriteA	; 068A
	ld d,019h	; 068D
	ld e,l	; 068F
	ld (iy+9),e	; 0690
	call Ym_WriteA	; 0693
	ld d,01ah	; 0696
	ld e,h	; 0698
	ld (iy+10),e	; 0699
	call Ym_WriteA	; 069C
	ld (0fa8ah),hl	; 069F
	ld d,012h	; 06A2
	ld l,(ix+1)	; 06A4
	ld (iy+2),l	; 06A7
	ld e,l	; 06AA
	call Ym_WriteA	; 06AB
	ld d,013h	; 06AE
	ld h,(ix+2)	; 06B0
	ld (iy+3),h	; 06B3
	ld e,h	; 06B6
	call Ym_WriteA	; 06B7
	ld d,014h	; 06BA
	ld c,(ix+3)	; 06BC
	ld (iy+4),c	; 06BF
	ld e,c	; 06C2
	call Ym_WriteA	; 06C3
	ld d,015h	; 06C6
	ld b,(ix+4)	; 06C8
	ld (iy+5),b	; 06CB
	ld e,b	; 06CE
	call Ym_WriteA	; 06CF
	ld (0fc46h),bc	; 06D2
	ld a,(ix+5)	; 06D6
	or a	; 06D9
	jr z,loc_06F6	; 06DA
	ld (0fc41h),a	; 06DC
	ld e,(ix+6)	; 06DF
	ld d,(ix+7)	; 06E2
	ld (0fc42h),de	; 06E5
	ld c,(ix+8)	; 06E9
	ld b,(ix+9)	; 06EC
	ld (0fc44h),bc	; 06EF
	call loc_07C8	; 06F3
loc_06F6:
	ld a,(0fc3bh)	; 06F6
	or a	; 06F9
	jr z,loc_0704	; 06FA
	ld a,(0fa89h)	; 06FC
	or a	; 06FF
	jr nz,loc_0712	; 0700
	jr loc_070A	; 0702
loc_0704:
	ld a,(0fa88h)	; 0704
	or a	; 0707
	jr nz,loc_0712	; 0708
loc_070A:
	ld d,01bh	; 070A
	ld e,(iy+11)	; 070C
	call Ym_WriteA	; 070F
loc_0712:
	ld de,01080h	; 0712
	ld (iy+0),e	; 0715
	call Ym_WriteA	; 0718
	ret	; 071B
loc_071C:
	ld (0fa8ah),hl	; 071C
	ld a,(0fc3bh)	; 071F
	or a	; 0722
	jr z,loc_072D	; 0723
	ld a,(0fa89h)	; 0725
	or a	; 0728
	jr nz,loc_073B	; 0729
	jr loc_0733	; 072B
loc_072D:
	ld a,(0fa88h)	; 072D
	or a	; 0730
	jr nz,loc_073B	; 0731
loc_0733:
	ld d,01bh	; 0733
	ld e,(iy+11)	; 0735
	call Ym_WriteA	; 0738
loc_073B:
	ld d,019h	; 073B
	ld e,l	; 073D
	ld (iy+9),e	; 073E
	call Ym_WriteA	; 0741
	ld d,01ah	; 0744
	ld e,h	; 0746
	ld (iy+10),e	; 0747
	call Ym_WriteA	; 074A
	ret	; 074D
; AdpcmB_End [C] end of an ADPCM-B sample: repeat or stop
AdpcmB_End:
	di	; 074E
	push iy	; 074F
	ld a,(0fc41h)	; 0751
	or a	; 0754
	jr z,loc_0787	; 0755
	cp 0ffh	; 0757
	jr z,loc_0762	; 0759
	dec a	; 075B
	ld (0fc41h),a	; 075C
	or a	; 075F
	jr z,loc_07B5	; 0760
loc_0762:
	ld hl,(0fc42h)	; 0762
	ld bc,(0fc44h)	; 0765
loc_0769:
	ld de,01000h	; 0769
	call Ym_WriteA	; 076C
	ld de,01c80h	; 076F
	call Ym_WriteA	; 0772
	ld de,01c00h	; 0775
	call Ym_WriteA	; 0778
	call loc_07C8	; 077B
	ld de,01080h	; 077E
	call Ym_WriteA	; 0781
	pop iy	; 0784
	ret	; 0786
loc_0787:
	ld de,01000h	; 0787
	call Ym_WriteA	; 078A
	ld iy,0fcd3h	; 078D
	ld (iy+0),000h	; 0791
	ld a,(0fc38h)	; 0795
	or a	; 0798
	jr nz,loc_07A6	; 0799
	ld a,(0fe33h)	; 079B
	or a	; 079E
	call nz,loc_07A9	; 079F
	xor a	; 07A2
	ld (0fe33h),a	; 07A3
loc_07A6:
	pop iy	; 07A6
	ret	; 07A8
loc_07A9:
	ld hl,0faa4h	; 07A9
	ld de,0fa8ah	; 07AC
	ld bc,0001ah	; 07AF
	ldir	; 07B2
	ret	; 07B4
loc_07B5:
	ld hl,(0fc44h)	; 07B5
	inc hl	; 07B8
	ld d,h	; 07B9
	ld e,l	; 07BA
	ld bc,(0fc46h)	; 07BB
	or a	; 07BF
	sbc hl,bc	; 07C0
	jr z,loc_0787	; 07C2
	ld h,d	; 07C4
	ld l,e	; 07C5
	jr loc_0769	; 07C6
loc_07C8:
	ld iy,0fc83h	; 07C8
	ld d,012h	; 07CC
	ld e,l	; 07CE
	ld (iy+2),e	; 07CF
	call Ym_WriteA	; 07D2
	ld d,013h	; 07D5
	ld e,h	; 07D7
	ld (iy+3),e	; 07D8
	call Ym_WriteA	; 07DB
	ld d,014h	; 07DE
	ld e,c	; 07E0
	ld (iy+4),e	; 07E1
	call Ym_WriteA	; 07E4
	ld d,015h	; 07E7
	ld e,b	; 07E9
	ld (iy+5),e	; 07EA
	call Ym_WriteA	; 07ED
	ret	; 07F0
; VoiceBank19_Get [C] A = number: IX = record of VoiceBank19
VoiceBank19_Get:
	ld l,a	; 07F1
	ld h,000h	; 07F2
	ld c,l	; 07F4
	ld b,000h	; 07F5
	add hl,hl	; 07F7
	add hl,hl	; 07F8
	add hl,hl	; 07F9
	push hl	; 07FA
	add hl,hl	; 07FB
	pop de	; 07FC
	add hl,de	; 07FD
	add hl,bc	; 07FE
	add hl,bc	; 07FF
	ld de,VoiceBank19	; 0800
	add hl,de	; 0803
	push hl	; 0804
	pop ix	; 0805
	ret	; 0807
loc_0808:
	ld l,a	; 0808
	ld h,000h	; 0809
	ld c,l	; 080B
	ld b,000h	; 080C
	add hl,hl	; 080E
	add hl,hl	; 080F
	add hl,hl	; 0810
	push hl	; 0811
	add hl,hl	; 0812
	pop de	; 0813
	add hl,de	; 0814
	add hl,bc	; 0815
	add hl,bc	; 0816
	ld de,dat_6588	; 0817
	add hl,de	; 081A
	push hl	; 081B
	pop ix	; 081C
	ret	; 081E
loc_081F:
	sub 080h	; 081F
	ld e,a	; 0821
	ld d,000h	; 0822
	ld hl,VoiceNumbers	; 0824
	add hl,de	; 0827
	ld a,(hl)	; 0828
	ret	; 0829
	sub 040h	; 082A not referenced
	ld e,a	; 082C not referenced
	ld d,000h	; 082D not referenced
	ld hl,dat_65C2	; 082F not referenced
	add hl,de	; 0832 not referenced
	ld a,(hl)	; 0833 not referenced
	ret	; 0834 not referenced
loc_0835:
	push bc	; 0835
	ld hl,0fa8ah	; 0836
	ld de,0faa4h	; 0839
	ld bc,0001ah	; 083C
	ldir	; 083F
	pop bc	; 0841
loc_0842:
	ld a,(ix+13)	; 0842
	ld (0fa90h),a	; 0845
	ld a,(ix+14)	; 0848
	and 00fh	; 084B
	ld (0fa8fh),a	; 084D
	ld e,(ix+15)	; 0850
	ld d,(ix+16)	; 0853
	ld (0fa92h),de	; 0856
	ld e,(ix+17)	; 085A
	ld d,(ix+18)	; 085D
	ld (0fa94h),de	; 0860
	ld e,(ix+19)	; 0864
	ld d,(ix+20)	; 0867
	ld (0fa96h),de	; 086A
	ld de,00000h	; 086E
	ld (0fa8ch),de	; 0871
	ld a,(ix+21)	; 0875
	ld (0fa9ch),a	; 0878
	ld a,(ix+22)	; 087B
	ld (0faa1h),a	; 087E
	ld a,(ix+23)	; 0881
	ld (0fa9dh),a	; 0884
	ld a,(ix+24)	; 0887
	ld (0fa9eh),a	; 088A
	ld a,(ix+25)	; 088D
	ld (0fa9fh),a	; 0890
	ret	; 0893
loc_0894:
	sub 0d0h	; 0894
	ld e,a	; 0896
	ld d,000h	; 0897
	ld hl,dat_65A2	; 0899
	add hl,de	; 089C
	add hl,de	; 089D
	ld e,(hl)	; 089E
	inc hl	; 089F
	ld h,(hl)	; 08A0
	ld l,e	; 08A1
	push hl	; 08A2
	pop ix	; 08A3
	push bc	; 08A5
	ld a,(OverrideCode)	; 08A6
	ld b,a	; 08A9
	ld a,(0fe3eh)	; 08AA
	cp b	; 08AD
	pop bc	; 08AE
	jr z,loc_08B6	; 08AF
	ld a,(0fe35h)	; 08B1
	or a	; 08B4
	ret nz	; 08B5
loc_08B6:
	ld iy,0fcd3h	; 08B6
	ld a,(iy+0)	; 08BA
	ld b,(ix+0)	; 08BD
	or a	; 08C0
	jr z,loc_08C8	; 08C1
	ld a,(iy+2)	; 08C3
	cp b	; 08C6
	ret c	; 08C7
loc_08C8:
	ld a,(0fc38h)	; 08C8
	or a	; 08CB
	jr z,loc_08D3	; 08CC
	ld a,(0fc39h)	; 08CE
	cp b	; 08D1
	ret c	; 08D2
loc_08D3:
	ld (iy+0),000h	; 08D3
	ld a,b	; 08D7
	ld (0fc39h),a	; 08D8
	ld a,0ffh	; 08DB
	ld (0fc38h),a	; 08DD
	ld (0fe33h),a	; 08E0
	ld hl,0f927h	; 08E3
	ld (hl),000h	; 08E6
	ld hl,0fa57h	; 08E8
	ld (hl),000h	; 08EB
	ld iy,0fddch	; 08ED
	ld a,00eh	; 08F1
	ld b,007h	; 08F3
	call loc_2A7C	; 08F5
	ld (iy+0),000h	; 08F8
	ld a,(ix+4)	; 08FC
	or 0c0h	; 08FF
	ld (iy+1),a	; 0901
	ld l,(ix+1)	; 0904
	ld h,(ix+2)	; 0907
	ld (iy+9),l	; 090A
	ld (iy+10),h	; 090D
	ld (iy+11),l	; 0910
	ld (iy+12),h	; 0913
	ld iy,0fac6h	; 0916
	ld b,(ix+3)	; 091A
	ld (iy+7),b	; 091D
	ret	; 0920
	ld a,(0fc39h)	; 0921 not referenced
	cp b	; 0924 not referenced
	ret	; 0925 not referenced
; PlaySsgEffect [C] codes $60 to $6B and $7F
PlaySsgEffect:
	di	; 0926
	ld a,(0fe3dh)	; 0927
	ld (0fe3eh),a	; 092A
loc_092D:
	call loc_0A3B	; 092D
	sub 060h	; 0930
	ld e,a	; 0932
	ld d,000h	; 0933
	ld hl,SsgEffectTable	; 0935
	add hl,de	; 0938
	add hl,de	; 0939
	ld e,(hl)	; 093A
	inc hl	; 093B
	ld h,(hl)	; 093C
	ld l,e	; 093D
	push hl	; 093E
	pop ix	; 093F
	ld iy,0fd9ch	; 0941
	push bc	; 0945
	ld a,(OverrideCode)	; 0946
	ld b,a	; 0949
	ld a,(0fe3eh)	; 094A
	cp b	; 094D
	pop bc	; 094E
	jr z,loc_0958	; 094F
	ld a,(0fe35h)	; 0951
	or a	; 0954
	ret nz	; 0955
	jr loc_095D	; 0956
loc_0958:
	ld a,004h	; 0958
	ld (0fe44h),a	; 095A
loc_095D:
	ld b,(ix+0)	; 095D
	ld a,(0fe1ch)	; 0960
	or a	; 0963
	jr z,loc_096B	; 0964
	ld a,(0fe1dh)	; 0966
	cp b	; 0969
	ret c	; 096A
loc_096B:
	ld a,b	; 096B
	ld (0fe1dh),a	; 096C
	ld a,0ffh	; 096F
	ld (0fe1ch),a	; 0971
	call Ssg_AllOff	; 0974
	ld de,00010h	; 0977
	ld hl,0f827h	; 097A
	ld (hl),000h	; 097D
	ld hl,0f877h	; 097F
	ld (hl),000h	; 0982
	add hl,de	; 0984
	ld (hl),000h	; 0985
	add hl,de	; 0987
	ld (hl),000h	; 0988
	ld hl,0f957h	; 098A
	ld (hl),000h	; 098D
	ld hl,0f9a7h	; 098F
	ld (hl),000h	; 0992
	add hl,de	; 0994
	ld (hl),000h	; 0995
	add hl,de	; 0997
	ld (hl),000h	; 0998
	ld a,005h	; 099A
	ld b,007h	; 099C
	call loc_2A7C	; 099E
	ld (iy+0),000h	; 09A1
	ld a,(ix+9)	; 09A5
	ld (iy+1),a	; 09A8
	ld l,(ix+1)	; 09AB
	ld h,(ix+2)	; 09AE
	ld (iy+9),l	; 09B1
	ld (iy+10),h	; 09B4
	ld (iy+11),l	; 09B7
	ld (iy+12),h	; 09BA
	ld de,00010h	; 09BD
	add iy,de	; 09C0
	ld a,006h	; 09C2
	ld b,007h	; 09C4
	call loc_2A7C	; 09C6
	ld (iy+0),000h	; 09C9
	ld a,(ix+10)	; 09CD
	ld (iy+1),a	; 09D0
	ld l,(ix+3)	; 09D3
	ld h,(ix+4)	; 09D6
	ld (iy+9),l	; 09D9
	ld (iy+10),h	; 09DC
	ld (iy+11),l	; 09DF
	ld (iy+12),h	; 09E2
	ld de,00010h	; 09E5
	add iy,de	; 09E8
	ld a,007h	; 09EA
	ld b,007h	; 09EC
	call loc_2A7C	; 09EE
	ld (iy+0),000h	; 09F1
	ld a,(ix+11)	; 09F5
	ld (iy+1),a	; 09F8
	ld l,(ix+5)	; 09FB
	ld h,(ix+6)	; 09FE
	ld (iy+9),l	; 0A01
	ld (iy+10),h	; 0A04
	ld (iy+11),l	; 0A07
	ld (iy+12),h	; 0A0A
	ld iy,0fdcch	; 0A0D
	ld a,000h	; 0A11
	ld b,007h	; 0A13
	call loc_2A7C	; 0A15
	ld (iy+0),000h	; 0A18
	ld a,(ix+12)	; 0A1C
	ld (iy+1),a	; 0A1F
	ld l,(ix+7)	; 0A22
	ld h,(ix+8)	; 0A25
	ld (iy+9),l	; 0A28
	ld (iy+10),h	; 0A2B
	ld (iy+11),l	; 0A2E
	ld (iy+12),h	; 0A31
	ld a,(ix+13)	; 0A34
	ld (0fe1eh),a	; 0A37
	ret	; 0A3A
loc_0A3B:
	push af	; 0A3B
	push hl	; 0A3C
	ld hl,0f806h	; 0A3D
	ld (hl),000h	; 0A40
	ld hl,0f811h	; 0A42
	ld (hl),000h	; 0A45
	ld hl,0f81ch	; 0A47
	ld (hl),000h	; 0A4A
	pop hl	; 0A4C
	pop af	; 0A4D
	ret	; 0A4E
; Fm_AllOff [C] stops the four FM channels (key off)
Fm_AllOff:
	ld de,02801h	; 0A4F
	call Ym_WriteA	; 0A52
	ld de,02802h	; 0A55
	call Ym_WriteA	; 0A58
	ld de,02805h	; 0A5B
	call Ym_WriteA	; 0A5E
	ld de,02806h	; 0A61
	call Ym_WriteA	; 0A64
	ret	; 0A67
; Ssg_AllOff [C] volume 0 on the three SSG channels
Ssg_AllOff:
	ld a,(0fe44h)	; 0A68
	cp 004h	; 0A6B
	ret z	; 0A6D
	ld de,00800h	; 0A6E
	call Ym_WriteA	; 0A71
	ld de,00900h	; 0A74
	call Ym_WriteA	; 0A77
	ld de,00a00h	; 0A7A
	call Ym_WriteA	; 0A7D
	ret	; 0A80
loc_0A81:
	push ix	; 0A81
	ld d,000h	; 0A83
	exx	; 0A85
	ld d,01ch	; 0A86
	exx	; 0A88
	ld e,087h	; 0A89
	call Ym_WriteB	; 0A8B
	exx	; 0A8E
	ld e,007h	; 0A8F
	call Ym_WriteA	; 0A91
	exx	; 0A94
	ld a,(0fe46h)	; 0A95
	or a	; 0A98
	jr nz,loc_0AA7	; 0A99
	ld e,088h	; 0A9B
	call Ym_WriteB	; 0A9D
	exx	; 0AA0
	ld e,008h	; 0AA1
	call Ym_WriteA	; 0AA3
	exx	; 0AA6
loc_0AA7:
	ld a,(0fe47h)	; 0AA7
	or a	; 0AAA
	jr nz,loc_0AB9	; 0AAB
	ld e,090h	; 0AAD
	call Ym_WriteB	; 0AAF
	exx	; 0AB2
	ld e,010h	; 0AB3
	call Ym_WriteA	; 0AB5
	exx	; 0AB8
loc_0AB9:
	ld a,(0fe48h)	; 0AB9
	or a	; 0ABC
	jr nz,loc_0ACB	; 0ABD
	ld e,0a0h	; 0ABF
	call Ym_WriteB	; 0AC1
	exx	; 0AC4
	ld e,020h	; 0AC5
	call Ym_WriteA	; 0AC7
	exx	; 0ACA
loc_0ACB:
	ld a,(0fe44h)	; 0ACB
	cp 003h	; 0ACE
	jr z,loc_0AE4	; 0AD0
	ld de,01001h	; 0AD2
	call Ym_WriteA	; 0AD5
	ld de,01000h	; 0AD8
	call Ym_WriteA	; 0ADB
	ld de,01c80h	; 0ADE
	call Ym_WriteA	; 0AE1
loc_0AE4:
	ld de,01c00h	; 0AE4
	call Ym_WriteA	; 0AE7
	ld de,0013fh	; 0AEA
	call Ym_WriteB	; 0AED
	pop ix	; 0AF0
	ret	; 0AF2
loc_0AF3:
	ld a,(0fe33h)	; 0AF3
	or a	; 0AF6
	jr nz,loc_0B01	; 0AF7
	ld a,(0fc38h)	; 0AF9
	or a	; 0AFC
	jr nz,loc_0B01	; 0AFD
	jr loc_0B2E	; 0AFF
loc_0B01:
	ld a,(0fe44h)	; 0B01
	cp 003h	; 0B04
	jr z,loc_0B2E	; 0B06
	ld de,01001h	; 0B08
	call Ym_WriteA	; 0B0B
	ld de,01000h	; 0B0E
	call Ym_WriteA	; 0B11
	ld de,01c80h	; 0B14
	call Ym_WriteA	; 0B17
	ld de,01c00h	; 0B1A
	call Ym_WriteA	; 0B1D
	xor a	; 0B20
	ld (0fc38h),a	; 0B21
	ld (0fe33h),a	; 0B24
	push hl	; 0B27
	ld hl,0fcd3h	; 0B28
	ld (hl),000h	; 0B2B
	pop hl	; 0B2D
loc_0B2E:
	push ix	; 0B2E
	ld ix,0fbech	; 0B30
	ld a,(0fe46h)	; 0B34
	or a	; 0B37
	jr nz,loc_0B5C	; 0B38
	ld a,(ix+0)	; 0B3A
	or a	; 0B3D
	jr nz,loc_0B48	; 0B3E
	ld a,(ix+7)	; 0B40
	or a	; 0B43
	jr nz,loc_0B48	; 0B44
	jr loc_0B5C	; 0B46
loc_0B48:
	ld (ix+0),000h	; 0B48
	ld (ix+7),000h	; 0B4C
	ld e,088h	; 0B50
	call Ym_WriteB	; 0B52
	exx	; 0B55
	ld e,008h	; 0B56
	call Ym_WriteA	; 0B58
	exx	; 0B5B
loc_0B5C:
	ld ix,0fbf6h	; 0B5C
	ld a,(0fe47h)	; 0B60
	or a	; 0B63
	jr nz,loc_0B88	; 0B64
	ld a,(ix+0)	; 0B66
	or a	; 0B69
	jr nz,loc_0B74	; 0B6A
	ld a,(ix+7)	; 0B6C
	or a	; 0B6F
	jr nz,loc_0B74	; 0B70
	jr loc_0B88	; 0B72
loc_0B74:
	ld (ix+0),000h	; 0B74
	ld (ix+7),000h	; 0B78
	ld e,090h	; 0B7C
	call Ym_WriteB	; 0B7E
	exx	; 0B81
	ld e,010h	; 0B82
	call Ym_WriteA	; 0B84
	exx	; 0B87
loc_0B88:
	ld ix,0fc00h	; 0B88
	ld a,(0fe48h)	; 0B8C
	or a	; 0B8F
	jr nz,loc_0BB4	; 0B90
	ld a,(ix+0)	; 0B92
	or a	; 0B95
	jr nz,loc_0BA0	; 0B96
	ld a,(ix+7)	; 0B98
	or a	; 0B9B
	jr nz,loc_0BA0	; 0B9C
	jr loc_0BB4	; 0B9E
loc_0BA0:
	ld (ix+0),000h	; 0BA0
	ld (ix+7),000h	; 0BA4
	ld e,0a0h	; 0BA8
	call Ym_WriteB	; 0BAA
	exx	; 0BAD
	ld e,020h	; 0BAE
	call Ym_WriteA	; 0BB0
	exx	; 0BB3
loc_0BB4:
	pop ix	; 0BB4
	ret	; 0BB6
; SystemCommand [C] codes $00 to $1B: jumps through SystemCommandTable
SystemCommand:
	ld a,(0fe3dh)	; 0BB7
	ld e,a	; 0BBA
	ld d,000h	; 0BBB
	ld hl,00bc4h	; 0BBD
	add hl,de	; 0BC0
	add hl,de	; 0BC1
	add hl,de	; 0BC2
	jp (hl)	; 0BC3
; SystemCommandTable [C] 28 jp instructions
SystemCommandTable:
	jp loc_0C3F	; 0BC4
	jp Cmd01_Shutdown	; 0BC7
	jp Cmd02_LogoTune	; 0BCA
	jp Cmd03_Restart	; 0BCD
	jp Cmd04_AllOff	; 0BD0
	jp Cmd05_StopMusic	; 0BD3
	jp Cmd06_StopEffects	; 0BD6
	jp Cmd07_AllowAll	; 0BD9
	jp Cmd08_AllowMusic	; 0BDC
	jp Cmd09_AllowEffects	; 0BDF
	jp Cmd0A_Fade	; 0BE2
	jp Cmd0B_VibratoBOn	; 0BE5
	jp Cmd0C_VibratoBOff	; 0BE8
	jp Cmd0D_ClearEffectState	; 0BEB
	jp Cmd0E_Tempo	; 0BEE
	jp Cmd0F_SsgOff	; 0BF1
	jp Cmd10_SelfTest	; 0BF4
	jp loc_0F14	; 0BF7
	jp loc_0F2B	; 0BFA
	jp loc_0F36	; 0BFD
	jp Cmd14_StopEffect18	; 0C00
	jp Cmd15_StopEffect1A	; 0C03
	jp loc_0D9D	; 0C06
	jp loc_0D8A	; 0C09
	jp Cmd18_Effect	; 0C0C
	jp Cmd19_VoiceB	; 0C0F
	jp Cmd1A_Effect	; 0C12
	jp Cmd1B_VoiceB	; 0C15
loc_0C18:
	ld a,000h	; 0C18
	out (00ch),a	; 0C1A
	out (000h),a	; 0C1C
	ld sp,0fffch	; 0C1E
	ld hl,00c4eh	; 0C21
	push hl	; 0C24
	retn	; 0C25
loc_0C27:
	ld a,000h	; 0C27
	out (00ch),a	; 0C29
	out (000h),a	; 0C2B
	ld sp,0fffch	; 0C2D
	ld hl,00e4ch	; 0C30
	push hl	; 0C33
	retn	; 0C34
loc_0C36:
	ld sp,0fffch	; 0C36
	ld hl,00f8dh	; 0C39
	push hl	; 0C3C
	retn	; 0C3D
loc_0C3F:
	ret	; 0C3F
; Cmd02_LogoTune [C] plays tune $5F, the jingle of the NEO-GEO logo: the system ROM sends $02 for its logo screen (SP-S2, $C1802E)
Cmd02_LogoTune:
	di	; 0C40
	xor a	; 0C41
	ld (0fed9h),a	; 0C42
	ld (0fe27h),a	; 0C45
	ld a,05fh	; 0C48
	push af	; 0C4A
	jp loc_1062	; 0C4B
; Cmd01_Shutdown [C] silences the chip, then waits in RAM
Cmd01_Shutdown:
	di	; 0C4E
	call Bank_SetDefault	; 0C4F
	xor a	; 0C52
	out (00ch),a	; 0C53
	ld b,030h	; 0C55
loc_0C57:
	djnz loc_0C57	; 0C57
	xor a	; 0C59
	out (00ch),a	; 0C5A
	ld (0fe33h),a	; 0C5C
	ld (0fe2dh),a	; 0C5F
	ld (0fe2ch),a	; 0C62
	di	; 0C65
	ld de,0b500h	; 0C66
	call Ym_WriteA	; 0C69
	call Ym_WriteB	; 0C6C
	ld de,0b600h	; 0C6F
	call Ym_WriteA	; 0C72
	call Ym_WriteB	; 0C75
	ld de,000bfh	; 0C78
	call Ym_WriteB	; 0C7B
	ld de,01001h	; 0C7E
	call Ym_WriteA	; 0C81
	ld de,01cbfh	; 0C84
	call Ym_WriteA	; 0C87
	ld de,01c00h	; 0C8A
	call Ym_WriteA	; 0C8D
	ld b,00dh	; 0C90
	ld de,dat_417F	; 0C92
loc_0C95:
	call Ym_WriteA	; 0C95
	call Ym_WriteB	; 0C98
	ex de,hl	; 0C9B
	ld de,00100h	; 0C9C
	add hl,de	; 0C9F
	ex de,hl	; 0CA0
	djnz loc_0C95	; 0CA1
	ld de,02801h	; 0CA3
	call Ym_WriteA	; 0CA6
	ld de,02802h	; 0CA9
	call Ym_WriteA	; 0CAC
	ld de,02805h	; 0CAF
	call Ym_WriteA	; 0CB2
	ld de,02806h	; 0CB5
	call Ym_WriteA	; 0CB8
	ld de,00800h	; 0CBB
	call Ym_WriteA	; 0CBE
	ld de,00900h	; 0CC1
	call Ym_WriteA	; 0CC4
	ld de,00a00h	; 0CC7
	call Ym_WriteA	; 0CCA
	ld hl,0fffdh	; 0CCD
	ld (hl),0c3h	; 0CD0
	ld (0fffeh),hl	; 0CD2
	ld a,001h	; 0CD5
	ld (0fedah),a	; 0CD7
	out (00ch),a	; 0CDA
	jp 0fffdh	; 0CDC
; Cmd18_Effect [C] next byte = number in EffectBank18
Cmd18_Effect:
	call Queue_WaitByte	; 0CDF
	or a	; 0CE2
	jp z,Command_Dispatch	; 0CE3
	cp 010h	; 0CE6
	jp c,Command_Dispatch	; 0CE8
	ld hl,EffectBank18Allowed	; 0CEB
	push bc	; 0CEE
	call Bitmap_Test	; 0CEF
	pop bc	; 0CF2
	or a	; 0CF3
	ret z	; 0CF4
	ld a,(0fe3dh)	; 0CF5
	di	; 0CF8
	push af	; 0CF9
	ld a,018h	; 0CFA
	ld (0fe3eh),a	; 0CFC
	xor a	; 0CFF
	ld (0ff28h),a	; 0D00
	pop af	; 0D03
	jp PlayEffectBank18	; 0D04
; Cmd1A_Effect [C] next byte = number in EffectBank1A
Cmd1A_Effect:
	call Queue_WaitByte	; 0D07
	or a	; 0D0A
	jp z,Command_Dispatch	; 0D0B
	cp 010h	; 0D0E
	jp c,Command_Dispatch	; 0D10
	ld hl,EffectBank1AAllowed	; 0D13
	push bc	; 0D16
	call Bitmap_Test	; 0D17
	pop bc	; 0D1A
	or a	; 0D1B
	ret z	; 0D1C
	ld a,(0fe3dh)	; 0D1D
	di	; 0D20
	push af	; 0D21
	ld a,018h	; 0D22
	ld (0fe3eh),a	; 0D24
	ld a,001h	; 0D27
	ld (0ff28h),a	; 0D29
	pop af	; 0D2C
	jp PlayEffectBank1A	; 0D2D
; Bitmap_Test [C] is number A allowed by the bitmap at HL
Bitmap_Test:
	ld c,a	; 0D30
	and 007h	; 0D31
	ld b,003h	; 0D33
loc_0D35:
	srl c	; 0D35
	djnz loc_0D35	; 0D37
	add hl,bc	; 0D39
	ld b,a	; 0D3A
	ld c,080h	; 0D3B
	or a	; 0D3D
	jr z,loc_0D44	; 0D3E
loc_0D40:
	srl c	; 0D40
	djnz loc_0D40	; 0D42
loc_0D44:
	ld a,c	; 0D44
	and (hl)	; 0D45
	ret	; 0D46
; Cmd19_VoiceB [C] same for ADPCM-B, first bank: its bitmap is empty here
Cmd19_VoiceB:
	call Queue_WaitByte	; 0D47
	or a	; 0D4A
	jp z,Command_Dispatch	; 0D4B
	cp 010h	; 0D4E
	jp c,Command_Dispatch	; 0D50
	ld hl,VoiceBank19Allowed	; 0D53
	push bc	; 0D56
	call Bitmap_Test	; 0D57
	pop bc	; 0D5A
	or a	; 0D5B
	ret z	; 0D5C
	xor a	; 0D5D
	ld (0ff28h),a	; 0D5E
	ld a,(0fe3dh)	; 0D61
	di	; 0D64
	jp loc_051C	; 0D65
; Cmd1B_VoiceB [C] same for ADPCM-B, second bank: its bitmap is empty here
Cmd1B_VoiceB:
	call Queue_WaitByte	; 0D68
	or a	; 0D6B
	jp z,Command_Dispatch	; 0D6C
	cp 010h	; 0D6F
	jp c,Command_Dispatch	; 0D71
	ld hl,VoiceBank1BAllowed	; 0D74
	push bc	; 0D77
	call Bitmap_Test	; 0D78
	pop bc	; 0D7B
	or a	; 0D7C
	ret z	; 0D7D
	ld a,001h	; 0D7E
	ld (0ff28h),a	; 0D80
	ld a,(0fe3dh)	; 0D83
	di	; 0D86
	jp loc_052E	; 0D87
loc_0D8A:
	ld a,(0fe42h)	; 0D8A
	xor 0ffh	; 0D8D
	ld (0fe42h),a	; 0D8F
	xor a	; 0D92
	ld (0fe43h),a	; 0D93
	ret	; 0D96
	ld a,0ffh	; 0D97 not referenced
	ld (0fed9h),a	; 0D99 not referenced
	ret	; 0D9C not referenced
loc_0D9D:
	xor a	; 0D9D
	ld (0fed9h),a	; 0D9E
	ret	; 0DA1
; Cmd14_StopEffect18 [C] stops effect number (next byte) of bank $18
Cmd14_StopEffect18:
	call Queue_WaitByte	; 0DA2
	or a	; 0DA5
	jp z,Command_Dispatch	; 0DA6
	cp 010h	; 0DA9
	jp c,Command_Dispatch	; 0DAB
	ld hl,EffectBank18Allowed	; 0DAE
	push bc	; 0DB1
	call Bitmap_Test	; 0DB2
	pop bc	; 0DB5
	or a	; 0DB6
	ret z	; 0DB7
	ld a,(0fe3dh)	; 0DB8
	di	; 0DBB
	ld a,e	; 0DBC
	ld iy,0fbech	; 0DBD
	ld bc,0030bh	; 0DC1
loc_0DC4:
	ld a,(iy+0)	; 0DC4
	or a	; 0DC7
	call nz,loc_0DDB	; 0DC8
	ld a,(iy+7)	; 0DCB
	or a	; 0DCE
	call nz,loc_0DDB	; 0DCF
	ld de,0000ah	; 0DD2
	add iy,de	; 0DD5
	inc c	; 0DD7
	djnz loc_0DC4	; 0DD8
	ret	; 0DDA
loc_0DDB:
	ld a,(iy+9)	; 0DDB
	or a	; 0DDE
	ret nz	; 0DDF
	ld a,(0fe3dh)	; 0DE0
	cp (iy+1)	; 0DE3
	ret nz	; 0DE6
	ld (iy+0),000h	; 0DE7
	ld (iy+7),000h	; 0DEB
	di	; 0DEF
	ld a,c	; 0DF0
	push bc	; 0DF1
	call loc_16D6	; 0DF2
	pop bc	; 0DF5
	ret	; 0DF6
; Cmd15_StopEffect1A [C] stops effect number (next byte) of bank $1A
Cmd15_StopEffect1A:
	call Queue_WaitByte	; 0DF7
	or a	; 0DFA
	jp z,Command_Dispatch	; 0DFB
	cp 010h	; 0DFE
	jp c,Command_Dispatch	; 0E00
	ld hl,EffectBank1AAllowed	; 0E03
	push bc	; 0E06
	call Bitmap_Test	; 0E07
	pop bc	; 0E0A
	or a	; 0E0B
	ret z	; 0E0C
	ld a,(0fe3dh)	; 0E0D
	di	; 0E10
	ld a,e	; 0E11
	ld iy,0fbech	; 0E12
	ld bc,0030bh	; 0E16
loc_0E19:
	ld a,(iy+0)	; 0E19
	or a	; 0E1C
	call nz,loc_0E30	; 0E1D
	ld a,(iy+7)	; 0E20
	or a	; 0E23
	call nz,loc_0E30	; 0E24
	ld de,0000ah	; 0E27
	add iy,de	; 0E2A
	inc c	; 0E2C
	djnz loc_0E19	; 0E2D
	ret	; 0E2F
loc_0E30:
	ld a,(iy+9)	; 0E30
	or a	; 0E33
	ret z	; 0E34
	ld a,(0fe3dh)	; 0E35
	cp (iy+1)	; 0E38
	ret nz	; 0E3B
	ld (iy+0),000h	; 0E3C
	ld (iy+7),000h	; 0E40
	di	; 0E44
	ld a,c	; 0E45
	push bc	; 0E46
	call loc_16D6	; 0E47
	pop bc	; 0E4A
	ret	; 0E4B
; Cmd03_Restart [C] silences the chip and restarts the program
Cmd03_Restart:
	di	; 0E4C
	call Bank_SetDefault	; 0E4D
	ld a,001h	; 0E50
	ld (0fedch),a	; 0E52
	xor a	; 0E55
	out (00ch),a	; 0E56
	out (000h),a	; 0E58
	ld d,0b5h	; 0E5A
	ld e,000h	; 0E5C
	call Ym_WriteA	; 0E5E
	call Ym_WriteB	; 0E61
	ld d,0b6h	; 0E64
	call Ym_WriteA	; 0E66
	call Ym_WriteB	; 0E69
	jp Reset	; 0E6C
; Cmd04_AllOff [C] stops every voice; effects stay off until another code
Cmd04_AllOff:
	di	; 0E6F
	xor a	; 0E70
	ld (0fed9h),a	; 0E71
	xor a	; 0E74
	ld (0fe33h),a	; 0E75
	ld (0fe2dh),a	; 0E78
	ld (0fe2ch),a	; 0E7B
	ld (0fcd3h),a	; 0E7E
	ld d,0b5h	; 0E81
	ld e,000h	; 0E83
	call Ym_WriteA	; 0E85
	call Ym_WriteB	; 0E88
	ld d,0b6h	; 0E8B
	call Ym_WriteA	; 0E8D
	call Ym_WriteB	; 0E90
	call loc_0AF3	; 0E93
	call Fm_AllOff	; 0E96
	call loc_0A81	; 0E99
	call Ssg_AllOff	; 0E9C
	call loc_17A2	; 0E9F
	ld a,0ffh	; 0EA2
	ld (0fe35h),a	; 0EA4
	ld (0fe34h),a	; 0EA7
	ret	; 0EAA
; Cmd05_StopMusic [C] stops the music and refuses it until $07 or $08
Cmd05_StopMusic:
	di	; 0EAB
	xor a	; 0EAC
	ld (0fed9h),a	; 0EAD
	call Fm_AllOff	; 0EB0
	ld a,0ffh	; 0EB3
	ld (0fe34h),a	; 0EB5
	call loc_17A2	; 0EB8
	xor a	; 0EBB
	ld (0fe2dh),a	; 0EBC
	ret	; 0EBF
; Cmd06_StopEffects [C] stops the effects and refuses them until $07 or $09
Cmd06_StopEffects:
	di	; 0EC0
	xor a	; 0EC1
	ld (0fed9h),a	; 0EC2
	call loc_0AF3	; 0EC5
	call Ssg_AllOff	; 0EC8
	ld a,0ffh	; 0ECB
	ld (0fe35h),a	; 0ECD
	ret	; 0ED0
; Cmd07_AllowAll [C] music and effects play again
Cmd07_AllowAll:
	di	; 0ED1
	call loc_178D	; 0ED2
	xor a	; 0ED5
	ld (0fe34h),a	; 0ED6
	ld (0fe35h),a	; 0ED9
	ret	; 0EDC
; Cmd08_AllowMusic [C]
Cmd08_AllowMusic:
	di	; 0EDD
	xor a	; 0EDE
	ld (0fe34h),a	; 0EDF
	call loc_178D	; 0EE2
	xor a	; 0EE5
	ret	; 0EE6
; Cmd09_AllowEffects [C]
Cmd09_AllowEffects:
	di	; 0EE7
	xor a	; 0EE8
	ld (0fe35h),a	; 0EE9
	call loc_178D	; 0EEC
	ret	; 0EEF
; Cmd0A_Fade [C] fade out, speed in the next byte
Cmd0A_Fade:
	call Queue_WaitByte	; 0EF0
	or a	; 0EF3
	jp z,Command_Dispatch	; 0EF4
	ld iy,0fabeh	; 0EF7
	ld a,(0fe3dh)	; 0EFB
	ld (iy+2),a	; 0EFE
	ld a,(0fe2ch)	; 0F01
	or a	; 0F04
	ret z	; 0F05
	ld a,001h	; 0F06
	ld (0fe27h),a	; 0F08
	ld a,002h	; 0F0B
	ld (0fe3ah),a	; 0F0D
	ld (0fe3bh),a	; 0F10
	ret	; 0F13
loc_0F14:
	xor a	; 0F14
	ld (0fe27h),a	; 0F15
	ld iy,0fabeh	; 0F18
	ld a,(iy+0)	; 0F1C
	and 0c7h	; 0F1F
	ld (iy+0),a	; 0F21
	ret	; 0F24
; Cmd0B_VibratoBOn [I] same flag as Music4C_VibratoBOn
Cmd0B_VibratoBOn:
	ld a,001h	; 0F25
	ld (0fc36h),a	; 0F27
	ret	; 0F2A
loc_0F2B:
	ld a,001h	; 0F2B
	ld (0fc37h),a	; 0F2D
	ret	; 0F30
; Cmd0C_VibratoBOff [I]
Cmd0C_VibratoBOff:
	xor a	; 0F31
	ld (0fc36h),a	; 0F32
	ret	; 0F35
loc_0F36:
	xor a	; 0F36
	ld (0fc37h),a	; 0F37
	ret	; 0F3A
loc_0F3B:
	ld a,0ffh	; 0F3B not referenced
	ld (0fecch),a	; 0F3D not referenced
	ld a,(0fe30h)	; 0F40 not referenced
	or a	; 0F43 not referenced
	jr nz,loc_0F3B	; 0F44 not referenced
	ld a,0ffh	; 0F46 not referenced
	ld (0fe30h),a	; 0F48 not referenced
	ld a,(0fe3dh)	; 0F4B not referenced
	and 003h	; 0F4E not referenced
	ld (0fe29h),a	; 0F50 not referenced
	ret	; 0F53 not referenced
	di	; 0F54 not referenced
	ld a,003h	; 0F55 not referenced
	ld (0fe29h),a	; 0F57 not referenced
	ret	; 0F5A not referenced
; Cmd0D_ClearEffectState [I] clears the state of the effect channels
Cmd0D_ClearEffectState:
	di	; 0F5B
	ld hl,0fc0ah	; 0F5C
	ld (hl),000h	; 0F5F
	ld de,0fc0bh	; 0F61
	ld bc,00029h	; 0F64
	ldir	; 0F67
	ret	; 0F69
	xor a	; 0F6A not referenced
	ld (0fc41h),a	; 0F6B not referenced
	ret	; 0F6E not referenced
; Cmd0F_SsgOff [C] stops the SSG effect
Cmd0F_SsgOff:
	di	; 0F6F
	ld a,(0fe44h)	; 0F70
	cp 004h	; 0F73
	ret z	; 0F75
	xor a	; 0F76
	ld (0fe1ch),a	; 0F77
	call Ssg_AllOff	; 0F7A
	ret	; 0F7D
; Cmd0E_Tempo [C] next byte = tempo of the music
Cmd0E_Tempo:
	call Queue_WaitByte	; 0F7E
	or a	; 0F81
	jp z,Command_Dispatch	; 0F82
	di	; 0F85
	ld a,(0fe3dh)	; 0F86
	call Tempo_Set	; 0F89
	ret	; 0F8C
; Cmd10_SelfTest [C] ROM checksum, then two RAM tests
Cmd10_SelfTest:
	di	; 0F8D
	call Bank_SetDefault	; 0F8E
	ld a,(0fedah)	; 0F91
	exx	; 0F94
	ld b,a	; 0F95
	exx	; 0F96
	ex af,af'	; 0F97
	ld a,080h	; 0F98
	ex af,af'	; 0F9A
	ld hl,00000h	; 0F9B
	xor a	; 0F9E
	ld (0fed9h),a	; 0F9F
loc_0FA2:
	add a,(hl)	; 0FA2
	inc hl	; 0FA3
	push af	; 0FA4
	ld a,h	; 0FA5
	cp 0f0h	; 0FA6
	jr z,loc_0FAD	; 0FA8
	pop af	; 0FAA
	jr loc_0FA2	; 0FAB
loc_0FAD:
	pop af	; 0FAD
	ld b,a	; 0FAE
	ld a,(00014h)	; 0FAF
	cp b	; 0FB2
	jr z,loc_0FBB	; 0FB3
	ex af,af'	; 0FB5
	set 0,a	; 0FB6
	ex af,af'	; 0FB8
	jr loc_0FBF	; 0FB9
loc_0FBB:
	ex af,af'	; 0FBB
	res 0,a	; 0FBC
	ex af,af'	; 0FBE
loc_0FBF:
	ld ix,00fc5h	; 0FBF
	jr loc_0FD4	; 0FC3
	ex af,af'	; 0FC5
	cp 080h	; 0FC6
	ld a,001h	; 0FC8
	jr z,loc_0FCE	; 0FCA
	ld a,000h	; 0FCC
loc_0FCE:
	out (00ch),a	; 0FCE
	exx	; 0FD0
	jp Reset	; 0FD1
loc_0FD4:
	ld hl,0f800h	; 0FD4
	ld de,0f801h	; 0FD7
	ld bc,007ffh	; 0FDA
	ld a,055h	; 0FDD
	ld (hl),a	; 0FDF
	ldir	; 0FE0
	ld hl,0f800h	; 0FE2
	ld bc,007ffh	; 0FE5
loc_0FE8:
	cpi	; 0FE8
	jp nz,loc_1012	; 0FEA
	jp pe,loc_0FE8	; 0FED
	ld hl,0f800h	; 0FF0
	ld de,0f801h	; 0FF3
	ld bc,007ffh	; 0FF6
	ld a,0aah	; 0FF9
	ld (hl),a	; 0FFB
	ldir	; 0FFC
	ld hl,0f800h	; 0FFE
	ld bc,007ffh	; 1001
loc_1004:
	cpi	; 1004
	jp nz,loc_1012	; 1006
	jp pe,loc_1004	; 1009
	ex af,af'	; 100C
	res 1,a	; 100D
	ex af,af'	; 100F
	jr loc_1016	; 1010
loc_1012:
	ex af,af'	; 1012
	set 1,a	; 1013
	ex af,af'	; 1015
loc_1016:
	ld hl,0f800h	; 1016
	ld bc,003ffh	; 1019
loc_101C:
	ld e,l	; 101C
	ld d,h	; 101D
	ld (hl),e	; 101E
	inc hl	; 101F
	ld (hl),d	; 1020
	inc hl	; 1021
	dec bc	; 1022
	ld a,b	; 1023
	or c	; 1024
	jr nz,loc_101C	; 1025
	ld hl,0f800h	; 1027
	ld bc,003ffh	; 102A
loc_102D:
	ld e,l	; 102D
	ld d,h	; 102E
	ld a,(hl)	; 102F
	cp e	; 1030
	jr nz,loc_1044	; 1031
	inc hl	; 1033
	ld a,(hl)	; 1034
	cp d	; 1035
	jr nz,loc_1044	; 1036
	inc hl	; 1038
	dec bc	; 1039
	ld a,b	; 103A
	or c	; 103B
	jr nz,loc_102D	; 103C
	ex af,af'	; 103E
	res 2,a	; 103F
	ex af,af'	; 1041
	jp (ix)	; 1042
loc_1044:
	ex af,af'	; 1044
	set 2,a	; 1045
	ex af,af'	; 1047
	jp (ix)	; 1048
; PlayMusic [C] codes $20 to $49: address in MusicTable, ROM window in MusicBanks
PlayMusic:
	di	; 104A
	ld a,(0fe3dh)	; 104B
loc_104E:
	push af	; 104E
	ld a,(0fe34h)	; 104F
	or a	; 1052
	jp nz,loc_131B	; 1053
	ld a,(0fe33h)	; 1056
	or a	; 1059
	jr nz,loc_1072	; 105A
	ld a,(0fc38h)	; 105C
	or a	; 105F
	jr nz,loc_1072	; 1060
loc_1062:
	xor a	; 1062
	ld (0fc41h),a	; 1063
	ld de,01001h	; 1066
	call Ym_WriteA	; 1069
	ld de,01000h	; 106C
	call Ym_WriteA	; 106F
loc_1072:
	ld a,0ffh	; 1072
	ld (0fe2dh),a	; 1074
	ld (0fe2ch),a	; 1077
	pop af	; 107A
	sub 020h	; 107B
	push af	; 107D
	push hl	; 107E
	push de	; 107F
	ld hl,MusicBanks	; 1080
	ld e,a	; 1083
	ld d,000h	; 1084
	add hl,de	; 1086
	ld a,(hl)	; 1087
	or a	; 1088
	jr nz,loc_10A0	; 1089
	ld a,01eh	; 108B
	in a,(008h)	; 108D
	ld a,00eh	; 108F
	in a,(009h)	; 1091
	ld a,006h	; 1093
	in a,(00ah)	; 1095
	ld a,002h	; 1097
	in a,(00bh)	; 1099
	pop de	; 109B
	pop hl	; 109C
	pop af	; 109D
	jr loc_10B3	; 109E
loc_10A0:
	ld a,02eh	; 10A0
	in a,(008h)	; 10A2
	ld a,016h	; 10A4
	in a,(009h)	; 10A6
	ld a,00ah	; 10A8
	in a,(00ah)	; 10AA
	ld a,004h	; 10AC
	in a,(00bh)	; 10AE
	pop de	; 10B0
	pop hl	; 10B1
	pop af	; 10B2
loc_10B3:
	ld e,a	; 10B3
	ld d,000h	; 10B4
	ld hl,MusicTable	; 10B6
	add hl,de	; 10B9
	add hl,de	; 10BA
	ld e,(hl)	; 10BB
	inc hl	; 10BC
	ld h,(hl)	; 10BD
	ld l,e	; 10BE
	push hl	; 10BF
	pop ix	; 10C0
	ld iy,0fcech	; 10C2
	call Fm_AllOff	; 10C6
	ld hl,0f837h	; 10C9
	ld de,00010h	; 10CC
	ld (hl),000h	; 10CF
	add hl,de	; 10D1
	ld (hl),000h	; 10D2
	add hl,de	; 10D4
	ld (hl),000h	; 10D5
	add hl,de	; 10D7
	ld (hl),000h	; 10D8
	ld de,00040h	; 10DA
	add hl,de	; 10DD
	ld b,007h	; 10DE
	ld de,00010h	; 10E0
loc_10E3:
	ld (hl),000h	; 10E3
	add hl,de	; 10E5
	djnz loc_10E3	; 10E6
	ld hl,0f967h	; 10E8
	ld de,00010h	; 10EB
	ld (hl),000h	; 10EE
	add hl,de	; 10F0
	ld (hl),000h	; 10F1
	add hl,de	; 10F3
	ld (hl),000h	; 10F4
	add hl,de	; 10F6
	ld (hl),000h	; 10F7
	ld de,00040h	; 10F9
	add hl,de	; 10FC
	ld b,007h	; 10FD
	ld de,00010h	; 10FF
loc_1102:
	ld (hl),000h	; 1102
	add hl,de	; 1104
	djnz loc_1102	; 1105
	ld a,(ix+23)	; 1107
	ld (0fe2fh),a	; 110A
	call Tempo_Set	; 110D
	ld a,001h	; 1110
	ld b,007h	; 1112
	call loc_2A7C	; 1114
	ld (iy+0),000h	; 1117
	ld a,(ix+27)	; 111B
	or 0c0h	; 111E
	ld (iy+1),a	; 1120
	ld a,0c0h	; 1123
	ld (0fb63h),a	; 1125
	ld l,(ix+1)	; 1128
	ld h,(ix+2)	; 112B
	ld (iy+9),l	; 112E
	ld (iy+10),h	; 1131
	ld (iy+11),l	; 1134
	ld (iy+12),h	; 1137
	ld de,00010h	; 113A
	add iy,de	; 113D
	ld a,002h	; 113F
	ld b,007h	; 1141
	call loc_2A7C	; 1143
	ld (iy+0),000h	; 1146
	ld a,(ix+29)	; 114A
	or 0c0h	; 114D
	ld (iy+1),a	; 114F
	ld a,0c0h	; 1152
	ld (0fb64h),a	; 1154
	ld l,(ix+3)	; 1157
	ld h,(ix+4)	; 115A
	ld (iy+9),l	; 115D
	ld (iy+10),h	; 1160
	ld (iy+11),l	; 1163
	ld (iy+12),h	; 1166
	ld de,00010h	; 1169
	add iy,de	; 116C
	ld a,003h	; 116E
	ld b,007h	; 1170
	call loc_2A7C	; 1172
	ld (iy+0),000h	; 1175
	ld a,(ix+31)	; 1179
	or 0c0h	; 117C
	ld (iy+1),a	; 117E
	ld a,0c0h	; 1181
	ld (0fbeah),a	; 1183
	ld l,(ix+5)	; 1186
	ld h,(ix+6)	; 1189
	ld (iy+9),l	; 118C
	ld (iy+10),h	; 118F
	ld (iy+11),l	; 1192
	ld (iy+12),h	; 1195
	ld de,00010h	; 1198
	add iy,de	; 119B
	ld a,004h	; 119D
	ld b,007h	; 119F
	call loc_2A7C	; 11A1
	ld (iy+0),000h	; 11A4
	ld a,(ix+33)	; 11A8
	or 0c0h	; 11AB
	ld (iy+1),a	; 11AD
	ld a,0c0h	; 11B0
	ld (0fbebh),a	; 11B2
	ld l,(ix+7)	; 11B5
	ld h,(ix+8)	; 11B8
	ld (iy+9),l	; 11BB
	ld (iy+10),h	; 11BE
	ld (iy+11),l	; 11C1
	ld (iy+12),h	; 11C4
	ld de,00010h	; 11C7
	add iy,de	; 11CA
	ld a,008h	; 11CC
	ld b,007h	; 11CE
	call loc_2A7C	; 11D0
	ld (iy+0),000h	; 11D3
	ld a,(ix+35)	; 11D7
	or 0c0h	; 11DA
	ld (iy+1),a	; 11DC
	ld l,(ix+9)	; 11DF
	ld h,(ix+10)	; 11E2
	ld (iy+9),l	; 11E5
	ld (iy+10),h	; 11E8
	ld (iy+11),l	; 11EB
	ld (iy+12),h	; 11EE
	ld de,00010h	; 11F1
	add iy,de	; 11F4
	ld a,009h	; 11F6
	ld b,007h	; 11F8
	call loc_2A7C	; 11FA
	ld (iy+0),000h	; 11FD
	ld a,(ix+37)	; 1201
	or 0c0h	; 1204
	ld (iy+1),a	; 1206
	ld l,(ix+11)	; 1209
	ld h,(ix+12)	; 120C
	ld (iy+9),l	; 120F
	ld (iy+10),h	; 1212
	ld (iy+11),l	; 1215
	ld (iy+12),h	; 1218
	ld de,00010h	; 121B
	add iy,de	; 121E
	ld a,00ah	; 1220
	ld b,007h	; 1222
	call loc_2A7C	; 1224
	ld (iy+0),000h	; 1227
	ld a,(ix+39)	; 122B
	or 0c0h	; 122E
	ld (iy+1),a	; 1230
	ld l,(ix+13)	; 1233
	ld h,(ix+14)	; 1236
	ld (iy+9),l	; 1239
	ld (iy+10),h	; 123C
	ld (iy+11),l	; 123F
	ld (iy+12),h	; 1242
	ld de,00010h	; 1245
	add iy,de	; 1248
	ld a,00bh	; 124A
	ld b,007h	; 124C
	call loc_2A7C	; 124E
	ld (iy+0),000h	; 1251
	ld a,(ix+41)	; 1255
	or 0c0h	; 1258
	ld (iy+1),a	; 125A
	ld l,(ix+15)	; 125D
	ld h,(ix+16)	; 1260
	ld (iy+9),l	; 1263
	ld (iy+10),h	; 1266
	ld (iy+11),l	; 1269
	ld (iy+12),h	; 126C
	ld de,00010h	; 126F
	add iy,de	; 1272
	ld a,00ch	; 1274
	ld b,007h	; 1276
	call loc_2A7C	; 1278
	ld (iy+0),000h	; 127B
	ld a,(ix+43)	; 127F
	or 0c0h	; 1282
	ld (iy+1),a	; 1284
	ld l,(ix+17)	; 1287
	ld h,(ix+18)	; 128A
	ld (iy+9),l	; 128D
	ld (iy+10),h	; 1290
	ld (iy+11),l	; 1293
	ld (iy+12),h	; 1296
	ld de,00010h	; 1299
	add iy,de	; 129C
	ld a,00dh	; 129E
	ld b,007h	; 12A0
	call loc_2A7C	; 12A2
	ld (iy+0),000h	; 12A5
	ld a,(ix+45)	; 12A9
	or 0c0h	; 12AC
	ld (iy+1),a	; 12AE
	ld l,(ix+19)	; 12B1
	ld h,(ix+20)	; 12B4
	ld (iy+9),l	; 12B7
	ld (iy+10),h	; 12BA
	ld (iy+11),l	; 12BD
	ld (iy+12),h	; 12C0
	ld de,00010h	; 12C3
	add iy,de	; 12C6
	ld a,00eh	; 12C8
	ld b,007h	; 12CA
	call loc_2A7C	; 12CC
	ld (iy+0),000h	; 12CF
	ld a,(ix+47)	; 12D3
	or 0c0h	; 12D6
	ld (iy+1),a	; 12D8
	ld l,(ix+21)	; 12DB
	ld h,(ix+22)	; 12DE
	ld (iy+9),l	; 12E1
	ld (iy+10),h	; 12E4
	ld (iy+11),l	; 12E7
	ld (iy+12),h	; 12EA
	ld de,00010h	; 12ED
	ld a,(0fe27h)	; 12F0
	or a	; 12F3
	jr nz,loc_1317	; 12F4
	ld iy,0fabeh	; 12F6
	ld b,(ix+24)	; 12FA
	ld (iy+1),b	; 12FD
	ld b,(ix+26)	; 1300
	ld (iy+7),b	; 1303
	ld e,(ix+25)	; 1306
	ld (iy+6),e	; 1309
	ld d,001h	; 130C
	call Ym_WriteB	; 130E
	ld hl,00000h	; 1311
	ld (0fe38h),hl	; 1314
loc_1317:
	call loc_17B0	; 1317
	ret	; 131A
loc_131B:
	pop af	; 131B
	ret	; 131C
loc_131D:
	ld a,(0fe35h)	; 131D
	or a	; 1320
	jp nz,loc_1344	; 1321
	push ix	; 1324
	ld ix,0f806h	; 1326
	ld bc,00300h	; 132A
loc_132D:
	push bc	; 132D
	xor a	; 132E
	cp (ix+0)	; 132F
	jr z,loc_1337	; 1332
	call loc_1352	; 1334
loc_1337:
	pop bc	; 1337
	inc c	; 1338
	inc c	; 1339
	ld de,0000bh	; 133A
	add ix,de	; 133D
	djnz loc_132D	; 133F
	pop ix	; 1341
	ret	; 1343
loc_1344:
	call Ssg_AllOff	; 1344
	ld a,(0fe44h)	; 1347
	cp 004h	; 134A
	ret z	; 134C
	xor a	; 134D
	ld (0fe1ch),a	; 134E
	ret	; 1351
loc_1352:
	dec (ix+8)	; 1352
	ret nz	; 1355
	ld l,(ix+1)	; 1356
	ld h,(ix+2)	; 1359
	ld e,(ix+3)	; 135C
	ld d,(ix+4)	; 135F
	or a	; 1362
	sbc hl,de	; 1363
	call loc_13B5	; 1365
	ld a,c	; 1368
	out (004h),a	; 1369
	rst 008h	; 136B
	push af	; 136C
	ld a,l	; 136D
	out (005h),a	; 136E
	rst 010h	; 1370
	pop af	; 1371
	inc a	; 1372
	out (004h),a	; 1373
	rst 008h	; 1375
	ld a,h	; 1376
	out (005h),a	; 1377
	ld a,(ix+7)	; 1379
	ld (ix+8),a	; 137C
	ld e,(ix+5)	; 137F
	ld d,000h	; 1382
	ld e,003h	; 1384
	ld d,000h	; 1386
	ld l,(ix+3)	; 1388
	ld h,(ix+4)	; 138B
	ld a,(0fe42h)	; 138E
	or a	; 1391
	jr z,loc_139B	; 1392
	sbc hl,de	; 1394
	call c,loc_13A9	; 1396
	jr loc_13A2	; 1399
loc_139B:
	ld a,(0fe43h)	; 139B
	or a	; 139E
	jr nz,loc_13A8	; 139F
	add hl,de	; 13A1
loc_13A2:
	ld (ix+3),l	; 13A2
	ld (ix+4),h	; 13A5
loc_13A8:
	ret	; 13A8
loc_13A9:
	ld (ix+0),000h	; 13A9
	call Ssg_AllOff	; 13AD
	xor a	; 13B0
	ld (0fe1ch),a	; 13B1
	ret	; 13B4
loc_13B5:
	push hl	; 13B5
	push de	; 13B6
	ld de,00070h	; 13B7
	or a	; 13BA
	sbc hl,de	; 13BB
	jr c,loc_13C2	; 13BD
	pop de	; 13BF
	pop hl	; 13C0
	ret	; 13C1
loc_13C2:
	pop de	; 13C2
	pop hl	; 13C3
	push af	; 13C4
	ld a,001h	; 13C5
	ld (0fe43h),a	; 13C7
	ld hl,00070h	; 13CA
	pop af	; 13CD
	ret	; 13CE
loc_13CF:
	push hl	; 13CF
	push ix	; 13D0
	exx	; 13D2
	ld d,000h	; 13D3
	cp 003h	; 13D5
	jr c,loc_13E9	; 13D7
	ld c,006h	; 13D9
	ld hl,0fb65h	; 13DB
	sub 002h	; 13DE
	ld e,a	; 13E0
	add hl,de	; 13E1
	exx	; 13E2
	ld c,007h	; 13E3
	ld h,004h	; 13E5
	jr loc_13F5	; 13E7
loc_13E9:
	ld c,004h	; 13E9
	ld hl,0fadeh	; 13EB
	ld e,a	; 13EE
	add hl,de	; 13EF
	exx	; 13F0
	ld c,005h	; 13F1
	ld h,000h	; 13F3
loc_13F5:
	ld b,a	; 13F5
	ld a,028h	; 13F6
	out (004h),a	; 13F8
	rst 008h	; 13FA
	ld a,b	; 13FB
	or h	; 13FC
	or d	; 13FD
	out (005h),a	; 13FE
	rst 010h	; 1400
	ld ix,0faceh	; 1401
	ld (ix+8),a	; 1405
	and 0f0h	; 1408
	or a	; 140A
	jp z,loc_1461	; 140B
	ld a,e	; 140E
	push af	; 140F
	and 01fh	; 1410
	ld e,a	; 1412
	ld d,000h	; 1413
	ld hl,dat_69B7	; 1415
	add hl,de	; 1418
	add hl,de	; 1419
	ld e,(hl)	; 141A
	inc hl	; 141B
	ld d,(hl)	; 141C
	pop af	; 141D
	ex (sp),ix	; 141E
	push af	; 1420
	push hl	; 1421
	ld l,(ix+15)	; 1422
	ld h,000h	; 1425
	bit 7,l	; 1427
	jr z,loc_142D	; 1429
	ld h,0ffh	; 142B
loc_142D:
	add hl,de	; 142D
	ex de,hl	; 142E
	pop hl	; 142F
	pop af	; 1430
	ex (sp),ix	; 1431
	rrca	; 1433
	rrca	; 1434
	and 038h	; 1435
	or d	; 1437
	ld d,a	; 1438
	ld a,0a4h	; 1439
	add a,b	; 143B
	exx	; 143C
	out (c),a	; 143D
	rst 008h	; 143F
	exx	; 1440
	out (c),d	; 1441
	rst 010h	; 1443
	ld a,0a0h	; 1444
	add a,b	; 1446
	exx	; 1447
	out (c),a	; 1448
	rst 008h	; 144A
	exx	; 144B
	out (c),e	; 144C
	rst 010h	; 144E
	push de	; 144F
	exx	; 1450
	ld e,070h	; 1451
	ld d,000h	; 1453
	add hl,de	; 1455
	pop de	; 1456
	ld (hl),e	; 1457
	inc hl	; 1458
	inc hl	; 1459
	inc hl	; 145A
	inc hl	; 145B
	ld (hl),d	; 145C
	exx	; 145D
	call loc_1D5C	; 145E
loc_1461:
	pop ix	; 1461
	pop hl	; 1463
	ret	; 1464
loc_1465:
	call loc_1528	; 1465
	ret c	; 1468
	push hl	; 1469
	sub 005h	; 146A
	ld c,e	; 146C
	ex af,af'	; 146D
	ld a,d	; 146E
	or a	; 146F
	ld e,000h	; 1470
	ld (0fe49h),a	; 1472
	jr z,loc_1481	; 1475
	ex af,af'	; 1477
	ld hl,ChannelBits	; 1478
	ld e,a	; 147B
	ld d,000h	; 147C
	add hl,de	; 147E
	ld e,(hl)	; 147F
	ex af,af'	; 1480
loc_1481:
	ld a,007h	; 1481
	out (004h),a	; 1483
	rst 008h	; 1485
	in a,(005h)	; 1486
	cpl	; 1488
	or e	; 1489
	cpl	; 148A
	ld d,007h	; 148B
	ld e,a	; 148D
	call Ym_WriteA	; 148E
	ld e,c	; 1491
	ld d,000h	; 1492
	ld a,e	; 1494
	and 01fh	; 1495
	ld e,a	; 1497
	ld hl,dat_69F7	; 1498
	add hl,de	; 149B
	add hl,de	; 149C
	ld e,(hl)	; 149D
	inc hl	; 149E
	ld d,(hl)	; 149F
	ld a,c	; 14A0
	and 0e0h	; 14A1
	jr z,loc_14AF	; 14A3
	rlca	; 14A5
	rlca	; 14A6
	rlca	; 14A7
	ld b,a	; 14A8
loc_14A9:
	srl d	; 14A9
	rr e	; 14AB
	djnz loc_14A9	; 14AD
loc_14AF:
	push af	; 14AF
	ld a,(0fe3ch)	; 14B0
	or a	; 14B3
	jr z,loc_14E0	; 14B4
	cp 005h	; 14B6
	jr z,loc_14D6	; 14B8
	cp 006h	; 14BA
	jr z,loc_14CA	; 14BC
	ld a,(0fe49h)	; 14BE
	or a	; 14C1
	jr z,loc_14E0	; 14C2
	ld (0f804h),de	; 14C4
	jr loc_14E0	; 14C8
loc_14CA:
	ld a,(0fe49h)	; 14CA
	or a	; 14CD
	jr z,loc_14E0	; 14CE
	ld (0f802h),de	; 14D0
	jr loc_14E0	; 14D4
loc_14D6:
	ld a,(0fe49h)	; 14D6
	or a	; 14D9
	jr z,loc_14E0	; 14DA
	ld (0f800h),de	; 14DC
loc_14E0:
	pop af	; 14E0
	ex af,af'	; 14E1
	add a,a	; 14E2
	ld h,a	; 14E3
	out (004h),a	; 14E4
	rst 008h	; 14E6
	ld a,e	; 14E7
	out (005h),a	; 14E8
	rst 010h	; 14EA
	ld a,h	; 14EB
	inc a	; 14EC
	out (004h),a	; 14ED
	rst 008h	; 14EF
	ld a,d	; 14F0
	out (005h),a	; 14F1
	rst 010h	; 14F3
	pop hl	; 14F4
	ret	; 14F5
loc_14F6:
	ld a,d	; 14F6
	or a	; 14F7
	jr z,loc_1516	; 14F8
	ld d,006h	; 14FA
	call Ym_WriteA	; 14FC
	ld a,007h	; 14FF
	out (004h),a	; 1501
	rst 008h	; 1503
	in a,(005h)	; 1504
	cpl	; 1506
	and 0c7h	; 1507
	ld d,a	; 1509
	ld a,(0fe1eh)	; 150A
	or d	; 150D
	cpl	; 150E
	ld d,007h	; 150F
	ld e,a	; 1511
	call Ym_WriteA	; 1512
	ret	; 1515
loc_1516:
	ld a,007h	; 1516
	out (004h),a	; 1518
	rst 008h	; 151A
	in a,(005h)	; 151B
	cpl	; 151D
	and 0c7h	; 151E
	cpl	; 1520
	ld d,007h	; 1521
	ld e,a	; 1523
	call Ym_WriteA	; 1524
	ret	; 1527
loc_1528:
	push af	; 1528
	push hl	; 1529
	cp 005h	; 152A
	jr z,loc_153C	; 152C
	cp 006h	; 152E
	jr z,loc_1537	; 1530
	ld hl,0f81ch	; 1532
	jr loc_153F	; 1535
loc_1537:
	ld hl,0f811h	; 1537
	jr loc_153F	; 153A
loc_153C:
	ld hl,0f806h	; 153C
loc_153F:
	xor a	; 153F
	or (hl)	; 1540
	jr nz,loc_1547	; 1541
	pop hl	; 1543
	pop af	; 1544
	or a	; 1545
	ret	; 1546
loc_1547:
	pop hl	; 1547
	pop af	; 1548
	scf	; 1549
	ret	; 154A
loc_154B:
	push hl	; 154B
	push ix	; 154C
	sub 008h	; 154E
	ld c,a	; 1550
	call EffectSlot_Get	; 1551
	jr c,loc_157B	; 1554
	ld a,(0fc3bh)	; 1556
	or a	; 1559
	jr z,loc_156E	; 155A
	ld a,(ix+7)	; 155C
	or a	; 155F
	jp z,loc_1461	; 1560
	ld a,d	; 1563
	or a	; 1564
	jp z,loc_16ED	; 1565
	ld a,c	; 1568
	call loc_2B75	; 1569
	jr loc_158A	; 156C
loc_156E:
	xor a	; 156E
	cp (ix+0)	; 156F
	jp nz,loc_1461	; 1572
	cp (ix+7)	; 1575
	jp nz,loc_1461	; 1578
loc_157B:
	ld a,d	; 157B
	or a	; 157C
	jp z,loc_16ED	; 157D
	ld a,(0fe27h)	; 1580
	or a	; 1583
	jr nz,loc_158A	; 1584
	ld a,c	; 1586
	call loc_2B75	; 1587
loc_158A:
	ld a,c	; 158A
	ex (sp),ix	; 158B
	bit 3,(ix+0)	; 158D
	ex (sp),ix	; 1591
	jp nz,loc_1461	; 1593
	call EffectBank18_Get	; 1596
	call loc_0262	; 1599
	jp loc_1461	; 159C
loc_159F:
	push hl	; 159F
	push ix	; 15A0
	ld a,b	; 15A2
	ld (0fc3ah),a	; 15A3
	ld a,(0fc3bh)	; 15A6
	or a	; 15A9
	jr z,loc_15B5	; 15AA
	ld a,(0fc38h)	; 15AC
	or a	; 15AF
	jr nz,loc_15BC	; 15B0
	jp loc_1461	; 15B2
loc_15B5:
	ld a,(0fe33h)	; 15B5
	or a	; 15B8
	jp nz,loc_1461	; 15B9
loc_15BC:
	ld a,(0fc38h)	; 15BC
	or a	; 15BF
	jr nz,loc_15CA	; 15C0
	ld a,(0fa88h)	; 15C2
	or a	; 15C5
	jr z,loc_15D0	; 15C6
	jr loc_15DB	; 15C8
loc_15CA:
	ld a,(0fa89h)	; 15CA
	or a	; 15CD
	jr nz,loc_15DB	; 15CE
loc_15D0:
	push ix	; 15D0
	ld ix,0fc83h	; 15D2
	ld (ix+11),b	; 15D6
	pop ix	; 15D9
loc_15DB:
	ld a,d	; 15DB
	or a	; 15DC
	jp z,loc_1726	; 15DD
	push de	; 15E0
	exx	; 15E1
	pop de	; 15E2
	exx	; 15E3
	ld a,(ix+8)	; 15E4
	or a	; 15E7
	jp z,loc_1634	; 15E8
	cp 001h	; 15EB
	jp z,loc_1678	; 15ED
	call loc_1772	; 15F0
	push hl	; 15F3
	ld a,(0fe40h)	; 15F4
	call VoiceBank19_Get	; 15F7
	pop hl	; 15FA
	push iy	; 15FB
	ld iy,0fc83h	; 15FD
	exx	; 1601
	ld a,(0fc38h)	; 1602
	or a	; 1605
	jr nz,loc_1610	; 1606
	ld a,(0fc34h)	; 1608
	or a	; 160B
	jr nz,loc_161B	; 160C
	jr loc_1616	; 160E
loc_1610:
	ld a,(0fc35h)	; 1610
	or a	; 1613
	jr nz,loc_161B	; 1614
loc_1616:
	push de	; 1616
	call loc_0842	; 1617
	pop de	; 161A
loc_161B:
	ld a,d	; 161B
	cp 005h	; 161C
	jp z,loc_16BB	; 161E
	call loc_1FA2	; 1621
	ld a,(0fc3ah)	; 1624
	ld b,a	; 1627
	call loc_1E0F	; 1628
	exx	; 162B
	call loc_0654	; 162C
	pop iy	; 162F
	jp loc_1461	; 1631
loc_1634:
	ld hl,(0fe40h)	; 1634
	call loc_174C	; 1637
	push hl	; 163A
	call VoiceBank19_Get	; 163B
	pop hl	; 163E
	push iy	; 163F
	ld iy,0fc83h	; 1641
	exx	; 1645
	ld a,(0fc38h)	; 1646
	or a	; 1649
	jr nz,loc_1654	; 164A
	ld a,(0fc34h)	; 164C
	or a	; 164F
	jr nz,loc_165F	; 1650
	jr loc_165A	; 1652
loc_1654:
	ld a,(0fc35h)	; 1654
	or a	; 1657
	jr nz,loc_165F	; 1658
loc_165A:
	push de	; 165A
	call loc_0842	; 165B
	pop de	; 165E
loc_165F:
	ld a,d	; 165F
	cp 005h	; 1660
	jp z,loc_16BB	; 1662
	call loc_1FA2	; 1665
	ld a,(0fc3ah)	; 1668
	ld b,a	; 166B
	call loc_1E0F	; 166C
	exx	; 166F
	call loc_0654	; 1670
	pop iy	; 1673
	jp loc_1461	; 1675
loc_1678:
	ld a,e	; 1678
	call VoiceBank19_Get	; 1679
	ld l,(ix+10)	; 167C
	ld h,(ix+11)	; 167F
	push iy	; 1682
	ld iy,0fc83h	; 1684
	exx	; 1688
	ld a,(0fc38h)	; 1689
	or a	; 168C
	jr nz,loc_1697	; 168D
	ld a,(0fc34h)	; 168F
	or a	; 1692
	jr nz,loc_16A2	; 1693
	jr loc_169D	; 1695
loc_1697:
	ld a,(0fc35h)	; 1697
	or a	; 169A
	jr nz,loc_16A2	; 169B
loc_169D:
	push de	; 169D
	call loc_0842	; 169E
	pop de	; 16A1
loc_16A2:
	ld a,d	; 16A2
	cp 005h	; 16A3
	jp z,loc_16BB	; 16A5
	call loc_1FA2	; 16A8
	ld a,(0fc3ah)	; 16AB
	ld b,a	; 16AE
	call loc_1E0F	; 16AF
	exx	; 16B2
	call loc_0654	; 16B3
	pop iy	; 16B6
	jp loc_1461	; 16B8
loc_16BB:
	exx	; 16BB
	call loc_071C	; 16BC
	pop iy	; 16BF
	jp loc_1461	; 16C1
loc_16C4:
	or a	; 16C4
	jp z,loc_1516	; 16C5
	cp 005h	; 16C8
	jr nc,loc_16CF	; 16CA
	jp loc_13CF	; 16CC
loc_16CF:
	cp 008h	; 16CF
	jr nc,loc_16D6	; 16D1
	jp loc_1465	; 16D3
loc_16D6:
	cp 00eh	; 16D6
	jp z,loc_1712	; 16D8
	push hl	; 16DB
	push ix	; 16DC
	sub 008h	; 16DE
	ld c,a	; 16E0
	call EffectSlot_Get	; 16E1
	jr c,loc_16ED	; 16E4
	xor a	; 16E6
	or (ix+0)	; 16E7
	jp nz,loc_170E	; 16EA
loc_16ED:
	ld a,c	; 16ED
	ld hl,ChannelBits	; 16EE
	ld e,a	; 16F1
	ld d,000h	; 16F2
	add hl,de	; 16F4
	ld e,(hl)	; 16F5
	ld b,e	; 16F6
	ex af,af'	; 16F7
	ld a,080h	; 16F8
	or e	; 16FA
	ld d,000h	; 16FB
	ld e,a	; 16FD
	call Ym_WriteB	; 16FE
	ex af,af'	; 1701
	ld e,b	; 1702
	ld d,01ch	; 1703
	call Ym_WriteA	; 1705
	ld de,01c00h	; 1708
	call Ym_WriteA	; 170B
loc_170E:
	pop ix	; 170E
	pop hl	; 1710
	ret	; 1711
loc_1712:
	ld a,(0fc3bh)	; 1712
	or a	; 1715
	jr nz,loc_171F	; 1716
	ld a,(0fe33h)	; 1718
	or a	; 171B
	ret nz	; 171C
	jr loc_1723	; 171D
loc_171F:
	ld a,(0fc38h)	; 171F
	ret z	; 1722
loc_1723:
	push hl	; 1723
	push ix	; 1724
loc_1726:
	push iy	; 1726
	ld de,01100h	; 1728
	call Ym_WriteA	; 172B
	pop iy	; 172E
	pop ix	; 1730
	pop hl	; 1732
	ret	; 1733
loc_1734:
	push de	; 1734
	ld l,a	; 1735
	ld h,000h	; 1736
	add hl,hl	; 1738
	add hl,hl	; 1739
	add hl,hl	; 173A
	ld de,dat_6686	; 173B
	add hl,de	; 173E
	pop de	; 173F
	ret	; 1740
loc_1741:
	push de	; 1741
	ld e,a	; 1742
	ld d,000h	; 1743
	ld hl,dat_65C2	; 1745
	add hl,de	; 1748
	ld a,(hl)	; 1749
	pop de	; 174A
	ret	; 174B
loc_174C:
	ld a,e	; 174C
	ld c,e	; 174D
	and 0e0h	; 174E
	rrca	; 1750
	ld b,a	; 1751
	rrca	; 1752
	rrca	; 1753
	rrca	; 1754
	rrca	; 1755
	ld e,a	; 1756
	ld d,000h	; 1757
	add hl,de	; 1759
	ex af,af'	; 175A
	ld a,(hl)	; 175B
	ex af,af'	; 175C
	ld hl,dat_6736	; 175D
	ld a,c	; 1760
	and 00fh	; 1761
	or b	; 1763
	ld e,a	; 1764
	ld d,000h	; 1765
	add hl,de	; 1767
	add hl,de	; 1768
	ld e,(hl)	; 1769
	inc hl	; 176A
	ld h,(hl)	; 176B
	ld l,e	; 176C
	ex af,af'	; 176D
	ld c,a	; 176E
	ex af,af'	; 176F
	ld a,c	; 1770
	ret	; 1771
loc_1772:
	ld a,e	; 1772
	ld c,e	; 1773
	and 0e0h	; 1774
	sub 040h	; 1776
	rrca	; 1778
	and 070h	; 1779
	ld e,a	; 177B
	ld a,c	; 177C
	and 00fh	; 177D
	or e	; 177F
	ld e,a	; 1780
	ld d,000h	; 1781
	ld hl,dat_6602	; 1783
	add hl,de	; 1786
	add hl,de	; 1787
	ld e,(hl)	; 1788
	inc hl	; 1789
	ld h,(hl)	; 178A
	ld l,e	; 178B
	ret	; 178C
loc_178D:
	ld de,Music37_TimerA	; 178D
	call Ym_WriteA	; 1790
	ret	; 1793
	ld de,02700h	; 1794 not referenced
	call Ym_WriteA	; 1797 not referenced
	ret	; 179A not referenced
	defb 011h,03ah,027h,0cdh,0c6h,02ah,0c9h	; 179B
loc_17A2:
	ld de,02735h	; 17A2
	call Ym_WriteA	; 17A5
	ret	; 17A8
loc_17A9:
	ld de,0271fh	; 17A9
	call Ym_WriteA	; 17AC
	ret	; 17AF
loc_17B0:
	ld de,0272fh	; 17B0
	call Ym_WriteA	; 17B3
	ret	; 17B6
loc_17B7:
	ret	; 17B7
loc_17B8:
	push bc	; 17B8
	push de	; 17B9
	push hl	; 17BA
	pop hl	; 17BB
	pop de	; 17BC
	pop bc	; 17BD
	ret	; 17BE
; Fm_LoadPatch [C] A = instrument number in FmPatches
Fm_LoadPatch:
	push af	; 17BF
	push ix	; 17C0
	push hl	; 17C2
	ld l,a	; 17C3
	ld h,000h	; 17C4
	add hl,hl	; 17C6
	add hl,hl	; 17C7
	push hl	; 17C8
	add hl,hl	; 17C9
	add hl,hl	; 17CA
	push hl	; 17CB
	add hl,hl	; 17CC
	pop de	; 17CD
	add hl,de	; 17CE
	pop de	; 17CF
	add hl,de	; 17D0
	ld de,FmPatches	; 17D1
	add hl,de	; 17D4
	push hl	; 17D5
	pop ix	; 17D6
	ld a,c	; 17D8
	cp 005h	; 17D9
	jp nc,loc_193D	; 17DB
	or a	; 17DE
	jp z,loc_193D	; 17DF
	cp 003h	; 17E2
	ld hl,0fadeh	; 17E4
	jr c,loc_17EE	; 17E7
	ld hl,0fb65h	; 17E9
	sub 002h	; 17EC
loc_17EE:
	ld e,a	; 17EE
	ld d,000h	; 17EF
	add hl,de	; 17F1
	push hl	; 17F2
	ld bc,00004h	; 17F3
	ld a,(ix+2)	; 17F6
	cp 004h	; 17F9
	call nc,loc_1942	; 17FB
	rrca	; 17FE
	rrca	; 17FF
	rrca	; 1800
	rrca	; 1801
	or (ix+6)	; 1802
	ld (hl),a	; 1805
	add hl,bc	; 1806
	ld a,(ix+4)	; 1807
	cp 004h	; 180A
	call nc,loc_1942	; 180C
	rrca	; 180F
	rrca	; 1810
	rrca	; 1811
	rrca	; 1812
	or (ix+8)	; 1813
	ld (hl),a	; 1816
	add hl,bc	; 1817
	ld a,(ix+3)	; 1818
	cp 004h	; 181B
	call nc,loc_1942	; 181D
	rrca	; 1820
	rrca	; 1821
	rrca	; 1822
	rrca	; 1823
	or (ix+7)	; 1824
	ld (hl),a	; 1827
	add hl,bc	; 1828
	ld a,(ix+5)	; 1829
	cp 004h	; 182C
	call nc,loc_1942	; 182E
	rrca	; 1831
	rrca	; 1832
	rrca	; 1833
	rrca	; 1834
	or (ix+9)	; 1835
	ld (hl),a	; 1838
	add hl,bc	; 1839
	push de	; 183A
	push hl	; 183B
	ld d,000h	; 183C
	ld e,(ix+1)	; 183E
	ld hl,dat_2BA6	; 1841
	add hl,de	; 1844
	ld e,(hl)	; 1845
	pop hl	; 1846
	bit 0,e	; 1847
	jr nz,loc_184F	; 1849
	ld a,(ix+10)	; 184B
	ld (hl),a	; 184E
loc_184F:
	add hl,bc	; 184F
	bit 2,e	; 1850
	jr nz,loc_1858	; 1852
	ld a,(ix+12)	; 1854
	ld (hl),a	; 1857
loc_1858:
	add hl,bc	; 1858
	bit 1,e	; 1859
	jr nz,loc_1861	; 185B
	ld a,(ix+11)	; 185D
	ld (hl),a	; 1860
loc_1861:
	add hl,bc	; 1861
	bit 3,e	; 1862
	jr nz,loc_186A	; 1864
	ld a,(ix+13)	; 1866
	ld (hl),a	; 1869
loc_186A:
	add hl,bc	; 186A
	pop de	; 186B
	ld a,(ix+14)	; 186C
	rrca	; 186F
	rrca	; 1870
	or (ix+18)	; 1871
	ld (hl),a	; 1874
	add hl,bc	; 1875
	ld a,(ix+16)	; 1876
	rrca	; 1879
	rrca	; 187A
	or (ix+20)	; 187B
	ld (hl),a	; 187E
	add hl,bc	; 187F
	ld a,(ix+15)	; 1880
	rrca	; 1883
	rrca	; 1884
	or (ix+19)	; 1885
	ld (hl),a	; 1888
	add hl,bc	; 1889
	ld a,(ix+17)	; 188A
	rrca	; 188D
	rrca	; 188E
	or (ix+21)	; 188F
	ld (hl),a	; 1892
	add hl,bc	; 1893
	xor a	; 1894
	bit 0,(ix+51)	; 1895
	jr z,loc_189D	; 1899
	ld a,080h	; 189B
loc_189D:
	or (ix+22)	; 189D
	ld (hl),a	; 18A0
	add hl,bc	; 18A1
	xor a	; 18A2
	bit 2,(ix+51)	; 18A3
	jr z,loc_18AB	; 18A7
	ld a,080h	; 18A9
loc_18AB:
	or (ix+24)	; 18AB
	ld (hl),a	; 18AE
	add hl,bc	; 18AF
	xor a	; 18B0
	bit 1,(ix+51)	; 18B1
	jr z,loc_18B9	; 18B5
	ld a,080h	; 18B7
loc_18B9:
	or (ix+23)	; 18B9
	ld (hl),a	; 18BC
	add hl,bc	; 18BD
	xor a	; 18BE
	bit 3,(ix+51)	; 18BF
	jr z,loc_18C7	; 18C3
	ld a,080h	; 18C5
loc_18C7:
	or (ix+25)	; 18C7
	ld (hl),a	; 18CA
	add hl,bc	; 18CB
	ld a,(ix+26)	; 18CC
	ld (hl),a	; 18CF
	add hl,bc	; 18D0
	ld a,(ix+28)	; 18D1
	ld (hl),a	; 18D4
	add hl,bc	; 18D5
	ld a,(ix+27)	; 18D6
	ld (hl),a	; 18D9
	add hl,bc	; 18DA
	ld a,(ix+29)	; 18DB
	ld (hl),a	; 18DE
	add hl,bc	; 18DF
	ld a,(ix+30)	; 18E0
	rrca	; 18E3
	rrca	; 18E4
	rrca	; 18E5
	rrca	; 18E6
	or (ix+34)	; 18E7
	ld (hl),a	; 18EA
	add hl,bc	; 18EB
	ld a,(ix+32)	; 18EC
	rrca	; 18EF
	rrca	; 18F0
	rrca	; 18F1
	rrca	; 18F2
	or (ix+36)	; 18F3
	ld (hl),a	; 18F6
	add hl,bc	; 18F7
	ld a,(ix+31)	; 18F8
	rrca	; 18FB
	rrca	; 18FC
	rrca	; 18FD
	rrca	; 18FE
	or (ix+35)	; 18FF
	ld (hl),a	; 1902
	add hl,bc	; 1903
	ld a,(ix+33)	; 1904
	rrca	; 1907
	rrca	; 1908
	rrca	; 1909
	rrca	; 190A
	or (ix+37)	; 190B
	ld (hl),a	; 190E
	add hl,bc	; 190F
	ld a,(ix+38)	; 1910
	ld (hl),a	; 1913
	add hl,bc	; 1914
	ld a,(ix+40)	; 1915
	ld (hl),a	; 1918
	add hl,bc	; 1919
	ld a,(ix+39)	; 191A
	ld (hl),a	; 191D
	add hl,bc	; 191E
	ld a,(ix+41)	; 191F
	ld (hl),a	; 1922
	pop hl	; 1923
	ld de,00080h	; 1924
	add hl,de	; 1927
	ld a,(ix+0)	; 1928
	rlca	; 192B
	rlca	; 192C
	rlca	; 192D
	or (ix+1)	; 192E
	ld (hl),a	; 1931
	add hl,bc	; 1932
	ld a,(hl)	; 1933
	and 0c0h	; 1934
	or (ix+50)	; 1936
	ld (hl),a	; 1939
	call loc_1947	; 193A
loc_193D:
	pop hl	; 193D
	pop ix	; 193E
	pop af	; 1940
	ret	; 1941
loc_1942:
	neg	; 1942
	or 004h	; 1944
	ret	; 1946
loc_1947:
	push iy	; 1947
	ld a,(0fe3ch)	; 1949
	ld b,a	; 194C
	ld iy,0fc83h	; 194D
	ld de,00010h	; 1951
loc_1954:
	add iy,de	; 1954
	djnz loc_1954	; 1956
	ld a,(ix+42)	; 1958
	ld (iy+2),a	; 195B
	ld a,(ix+43)	; 195E
	ld (iy+3),a	; 1961
	ld a,(ix+44)	; 1964
	ld (iy+0),a	; 1967
	ld a,(ix+45)	; 196A
	ld (iy+1),a	; 196D
	ld (iy+8),000h	; 1970
	ld b,(ix+46)	; 1974
	ld e,(ix+47)	; 1977
	ld d,000h	; 197A
	call loc_198E	; 197C
	ld (iy+4),e	; 197F
	ld (iy+5),d	; 1982
	ld a,(ix+48)	; 1985
	ld (iy+15),a	; 1988
	pop iy	; 198B
	ret	; 198D
loc_198E:
	ld hl,00000h	; 198E
	ld a,b	; 1991
	or a	; 1992
	jp z,loc_19A0	; 1993
	ld a,e	; 1996
	or a	; 1997
	call m,loc_19A4	; 1998
loc_199B:
	add hl,de	; 199B
	djnz loc_199B	; 199C
	ex de,hl	; 199E
	ret	; 199F
loc_19A0:
	ld de,00000h	; 19A0
	ret	; 19A3
loc_19A4:
	ld d,0ffh	; 19A4
	ret	; 19A6
loc_19A7:
	cp 005h	; 19A7
	ret nc	; 19A9
	or a	; 19AA
	ret z	; 19AB
	push hl	; 19AC
	cp 003h	; 19AD
	jr c,loc_19B5	; 19AF
	sub 002h	; 19B1
	jr loc_19CA	; 19B3
loc_19B5:
	ld hl,0fadeh	; 19B5
	ld e,a	; 19B8
	ld d,000h	; 19B9
	add hl,de	; 19BB
	push hl	; 19BC
	exx	; 19BD
	pop hl	; 19BE
	ld c,004h	; 19BF
	ld b,a	; 19C1
	exx	; 19C2
	ld c,030h	; 19C3
	add a,c	; 19C5
	ld c,005h	; 19C6
	jr loc_19DD	; 19C8
loc_19CA:
	ld hl,0fb65h	; 19CA
	ld e,a	; 19CD
	ld d,000h	; 19CE
	add hl,de	; 19D0
	push hl	; 19D1
	exx	; 19D2
	pop hl	; 19D3
	ld c,006h	; 19D4
	ld b,a	; 19D6
	exx	; 19D7
	ld c,030h	; 19D8
	add a,c	; 19DA
	ld c,007h	; 19DB
loc_19DD:
	ld b,007h	; 19DD
loc_19DF:
	push bc	; 19DF
	ld b,004h	; 19E0
loc_19E2:
	exx	; 19E2
	out (c),a	; 19E3
	rst 008h	; 19E5
	exx	; 19E6
	outi	; 19E7
	rst 010h	; 19E9
	inc hl	; 19EA
	inc hl	; 19EB
	inc hl	; 19EC
	add a,004h	; 19ED
	inc b	; 19EF
	djnz loc_19E2	; 19F0
	pop bc	; 19F2
	djnz loc_19DF	; 19F3
	exx	; 19F5
	ld de,00080h	; 19F6
	add hl,de	; 19F9
	ld a,0b0h	; 19FA
	add a,b	; 19FC
	out (c),a	; 19FD
	rst 008h	; 19FF
	ld a,(hl)	; 1A00
	exx	; 1A01
	out (c),a	; 1A02
	rst 010h	; 1A04
	exx	; 1A05
	inc hl	; 1A06
	inc hl	; 1A07
	inc hl	; 1A08
	inc hl	; 1A09
	ld a,0b4h	; 1A0A
	add a,b	; 1A0C
	out (c),a	; 1A0D
	rst 008h	; 1A0F
	ld a,(hl)	; 1A10
	exx	; 1A11
	out (c),a	; 1A12
	rst 010h	; 1A14
	pop hl	; 1A15
	ret	; 1A16
loc_1A17:
	push af	; 1A17
	ld b,(iy+2)	; 1A18
	ld a,(0fe38h)	; 1A1B
	add a,b	; 1A1E
	ld (0fe38h),a	; 1A1F
	jr nc,loc_1A2F	; 1A22
	ld a,(0fe39h)	; 1A24
	add a,0c0h	; 1A27
	ld (0fe39h),a	; 1A29
	call c,loc_1A31	; 1A2C
loc_1A2F:
	pop af	; 1A2F
	ret	; 1A30
loc_1A31:
	ld a,(iy+0)	; 1A31
	and 028h	; 1A34
	cp 028h	; 1A36
	jp z,loc_1B9E	; 1A38
	ld a,001h	; 1A3B
	add a,(iy+1)	; 1A3D
	ld (iy+1),a	; 1A40
	ld a,03ch	; 1A43
	cp (iy+1)	; 1A45
	call c,loc_1AEA	; 1A48
	ld a,05ah	; 1A4B
	cp (iy+1)	; 1A4D
	call c,loc_1ACF	; 1A50
	push ix	; 1A53
	ld ix,0fd2ch	; 1A55
	dec (ix+2)	; 1A59
	call z,loc_1AC6	; 1A5C
	call m,loc_1AC6	; 1A5F
	ld ix,0fd3ch	; 1A62
	dec (ix+2)	; 1A66
	call z,loc_1AC6	; 1A69
	call m,loc_1AC6	; 1A6C
	ld ix,0fd4ch	; 1A6F
	dec (ix+2)	; 1A73
	call z,loc_1AC6	; 1A76
	call m,loc_1AC6	; 1A79
	ld ix,0fd5ch	; 1A7C
	dec (ix+2)	; 1A80
	call z,loc_1AC6	; 1A83
	call m,loc_1AC6	; 1A86
	ld ix,0fd6ch	; 1A89
	dec (ix+2)	; 1A8D
	call z,loc_1AC6	; 1A90
	call m,loc_1AC6	; 1A93
	ld ix,0fd7ch	; 1A96
	dec (ix+2)	; 1A9A
	call z,loc_1AC6	; 1A9D
	call m,loc_1AC6	; 1AA0
	pop ix	; 1AA3
	push ix	; 1AA5
	ld ix,0fd8ch	; 1AA7
	ld a,(ix+2)	; 1AAB
	sub 005h	; 1AAE
	bit 7,a	; 1AB0
	call nz,loc_1AE8	; 1AB2
	ld (ix+2),a	; 1AB5
	pop ix	; 1AB8
	ld a,(iy+7)	; 1ABA
	sub 006h	; 1ABD
	call c,loc_1AE1	; 1ABF
	ld (iy+7),a	; 1AC2
	ret	; 1AC5
loc_1AC6:
	ld (ix+2),000h	; 1AC6
	ld (ix+1),000h	; 1ACA
	ret	; 1ACE
loc_1ACF:
	ld (iy+1),07eh	; 1ACF
	set 3,(iy+0)	; 1AD3
	ret	; 1AD7
	ld (iy+6),001h	; 1AD8 not referenced
	set 4,(iy+0)	; 1ADC not referenced
	ret	; 1AE0 not referenced
loc_1AE1:
	ld a,000h	; 1AE1
	set 5,(iy+0)	; 1AE3
	ret	; 1AE7
loc_1AE8:
	xor a	; 1AE8
	ret	; 1AE9
loc_1AEA:
	push hl	; 1AEA
	xor a	; 1AEB
	ld (0fd2dh),a	; 1AEC
	ld (0fd3dh),a	; 1AEF
	ld (0fd4dh),a	; 1AF2
	ld (0fd5dh),a	; 1AF5
	ld (0fd6dh),a	; 1AF8
	ld (0fd7dh),a	; 1AFB
	pop hl	; 1AFE
	ret	; 1AFF
loc_1B00:
	bit 0,(ix+1)	; 1B00
	ret z	; 1B04
	ld a,(iy+1)	; 1B05
	add a,(ix+2)	; 1B08
	add a,(ix+3)	; 1B0B
	jr c,loc_1B14	; 1B0E
	cp 03fh	; 1B10
	jr c,loc_1B1A	; 1B12
loc_1B14:
	ld (ix+1),000h	; 1B14
	ld a,03fh	; 1B18
loc_1B1A:
	ld b,a	; 1B1A
	ld a,(0fe3ch)	; 1B1B
	call loc_2ADC	; 1B1E
	ret	; 1B21
loc_1B22:
	bit 0,(ix+1)	; 1B22
	ret z	; 1B26
	ld a,(ix+2)	; 1B27
	sub (ix+3)	; 1B2A
	jr nc,loc_1B35	; 1B2D
	ld a,001h	; 1B2F
	ld (ix+1),000h	; 1B31
loc_1B35:
	push af	; 1B35
	push ix	; 1B36
	ld a,(0fe3ch)	; 1B38
	sub 008h	; 1B3B
	call EffectSlot_Get	; 1B3D
	jr c,loc_1B4D	; 1B40
	xor a	; 1B42
	or (ix+7)	; 1B43
	jr nz,loc_1B61	; 1B46
	or (ix+0)	; 1B48
	jr nz,loc_1B61	; 1B4B
loc_1B4D:
	pop ix	; 1B4D
	pop af	; 1B4F
	ld b,a	; 1B50
	ld a,(ix+1)	; 1B51
	and 0c0h	; 1B54
	or b	; 1B56
	ld b,a	; 1B57
	ld a,(0fe3ch)	; 1B58
	sub 008h	; 1B5B
	call loc_2B75	; 1B5D
	ret	; 1B60
loc_1B61:
	pop ix	; 1B61
	pop af	; 1B63
	ret	; 1B64
loc_1B65:
	bit 0,(ix+1)	; 1B65
	ret z	; 1B69
	ld a,(iy+7)	; 1B6A
	bit 7,(ix+2)	; 1B6D
	jr nz,loc_1B7A	; 1B71
	add a,(ix+2)	; 1B73
	jr c,loc_1B8F	; 1B76
	jr loc_1B80	; 1B78
loc_1B7A:
	add a,(ix+2)	; 1B7A
	jp m,loc_1B8F	; 1B7D
loc_1B80:
	sub (ix+3)	; 1B80
	jr c,loc_1B8F	; 1B83
	sub (ix+3)	; 1B85
	jr c,loc_1B8F	; 1B88
	sub (ix+3)	; 1B8A
	jr nc,loc_1B94	; 1B8D
loc_1B8F:
	ld (ix+1),000h	; 1B8F
	xor a	; 1B93
loc_1B94:
	ld b,a	; 1B94
	ld a,(0fe33h)	; 1B95
	or a	; 1B98
	ret nz	; 1B99
	call loc_2B92	; 1B9A
	ret	; 1B9D
loc_1B9E:
	ld a,(iy+0)	; 1B9E
	and 0c7h	; 1BA1
	ld (iy+0),a	; 1BA3
	xor a	; 1BA6
	ld (0fe27h),a	; 1BA7
	jp loc_290D	; 1BAA
loc_1BAD:
	cp 005h	; 1BAD
	ret nc	; 1BAF
	ld b,a	; 1BB0
	dec a	; 1BB1
	ld e,a	; 1BB2
	ld d,000h	; 1BB3
	ld hl,0fc3dh	; 1BB5
	add hl,de	; 1BB8
	ld a,(hl)	; 1BB9
	or a	; 1BBA
	ret nz	; 1BBB
	ex af,af'	; 1BBC
	ld a,b	; 1BBD
	ex af,af'	; 1BBE
	call loc_1D82	; 1BBF
	ld e,(iy+4)	; 1BC2
	ld d,(iy+5)	; 1BC5
	ld hl,00000h	; 1BC8
	or a	; 1BCB
	sbc hl,de	; 1BCC
	ret z	; 1BCE
	bit 2,(iy+8)	; 1BCF
	ret nz	; 1BD3
	bit 4,(iy+8)	; 1BD4
	jr nz,loc_1BEA	; 1BD8
	bit 3,(iy+8)	; 1BDA
	jr nz,loc_1BEA	; 1BDE
	dec (iy+14)	; 1BE0
	ret nz	; 1BE3
	ld a,(iy+3)	; 1BE4
	ld (iy+14),a	; 1BE7
loc_1BEA:
	set 4,(iy+8)	; 1BEA
	res 0,(iy+8)	; 1BEE
	dec (iy+10)	; 1BF2
	ret nz	; 1BF5
	ld a,(iy+15)	; 1BF6
	ld (iy+10),a	; 1BF9
	ld hl,01d10h	; 1BFC
	push hl	; 1BFF
	ld c,(iy+0)	; 1C00
	ld b,(iy+1)	; 1C03
	ld a,d	; 1C06
	or a	; 1C07
	jp p,loc_1C17	; 1C08
	ld hl,00000h	; 1C0B
	or a	; 1C0E
	sbc hl,bc	; 1C0F
	ld c,l	; 1C11
	ld b,h	; 1C12
	set 0,(iy+8)	; 1C13
loc_1C17:
	ld l,(iy+6)	; 1C17
	ld h,(iy+7)	; 1C1A
	ld a,(iy+2)	; 1C1D
	or a	; 1C20
	jp z,loc_1C3D	; 1C21
	cp 001h	; 1C24
	jp z,loc_1C54	; 1C26
	cp 002h	; 1C29
	jp z,loc_1C77	; 1C2B
	cp 003h	; 1C2E
	jp z,loc_1CAE	; 1C30
	cp 004h	; 1C33
	jp z,loc_1CCA	; 1C35
	jp loc_1CE7	; 1C38
loc_1C3B:
	ex de,hl	; 1C3B
	ret	; 1C3C
loc_1C3D:
	add hl,bc	; 1C3D
	ld c,l	; 1C3E
	ld b,h	; 1C3F
	or a	; 1C40
	bit 0,(iy+8)	; 1C41
	call nz,loc_1C3B	; 1C45
	sbc hl,de	; 1C48
	call p,loc_1D08	; 1C4A
	ld (iy+6),c	; 1C4D
	ld (iy+7),b	; 1C50
	ret	; 1C53
loc_1C54:
	bit 1,(iy+8)	; 1C54
	jr nz,loc_1C6A	; 1C58
	call loc_1C7D	; 1C5A
	bit 1,(iy+8)	; 1C5D
	jr nz,loc_1C73	; 1C61
loc_1C63:
	ld c,(iy+4)	; 1C63
	ld b,(iy+5)	; 1C66
	ret	; 1C69
loc_1C6A:
	call loc_1C94	; 1C6A
	bit 1,(iy+8)	; 1C6D
	jr z,loc_1C63	; 1C71
loc_1C73:
	ld bc,00000h	; 1C73
	ret	; 1C76
loc_1C77:
	bit 1,(iy+8)	; 1C77
	jr nz,loc_1C94	; 1C7B
loc_1C7D:
	add hl,bc	; 1C7D
	ld c,l	; 1C7E
	ld b,h	; 1C7F
	or a	; 1C80
	bit 0,(iy+8)	; 1C81
	call nz,loc_1C3B	; 1C85
	sbc hl,de	; 1C88
	call p,loc_1CFD	; 1C8A
	ld (iy+6),c	; 1C8D
	ld (iy+7),b	; 1C90
	ret	; 1C93
loc_1C94:
	sbc hl,bc	; 1C94
	ld c,l	; 1C96
	ld b,h	; 1C97
	ld de,00000h	; 1C98
	bit 0,(iy+8)	; 1C9B
	call nz,loc_1C3B	; 1C9F
	sbc hl,de	; 1CA2
	call m,loc_1D08	; 1CA4
	ld (iy+6),c	; 1CA7
	ld (iy+7),b	; 1CAA
	ret	; 1CAD
loc_1CAE:
	push de	; 1CAE
	ld e,(iy+9)	; 1CAF
	ld d,000h	; 1CB2
	ld a,(de)	; 1CB4
	inc e	; 1CB5
	ld (iy+9),e	; 1CB6
	pop de	; 1CB9
	bit 1,a	; 1CBA
	jr nz,loc_1CC6	; 1CBC
	bit 1,(iy+8)	; 1CBE
	jr z,loc_1C7D	; 1CC2
	jr loc_1C94	; 1CC4
loc_1CC6:
	ld bc,00000h	; 1CC6
	ret	; 1CC9
loc_1CCA:
	bit 1,(iy+8)	; 1CCA
	jr nz,loc_1CDA	; 1CCE
	call loc_1CFD	; 1CD0
	ld (iy+6),c	; 1CD3
	ld (iy+7),b	; 1CD6
	ret	; 1CD9
loc_1CDA:
	call loc_1C94	; 1CDA
	bit 1,(iy+8)	; 1CDD
	ret nz	; 1CE1
	set 2,(iy+8)	; 1CE2
	ret	; 1CE6
loc_1CE7:
	bit 1,(iy+8)	; 1CE7
	jr nz,loc_1CF0	; 1CEB
	jp loc_1C7D	; 1CED
loc_1CF0:
	call loc_1C94	; 1CF0
	bit 1,(iy+8)	; 1CF3
	ret nz	; 1CF7
	set 2,(iy+8)	; 1CF8
	ret	; 1CFC
loc_1CFD:
	set 1,(iy+8)	; 1CFD
	ld c,(iy+4)	; 1D01
	ld b,(iy+5)	; 1D04
	ret	; 1D07
loc_1D08:
	res 1,(iy+8)	; 1D08
	ld bc,00000h	; 1D0C
	ret	; 1D0F
	ex af,af'	; 1D10 not referenced
	ld d,a	; 1D11 not referenced
	ex af,af'	; 1D12 not referenced
	ld a,d	; 1D13 not referenced
	call loc_1D3F	; 1D14 not referenced
	add hl,bc	; 1D17 not referenced
	ex af,af'	; 1D18 not referenced
	cp 003h	; 1D19 not referenced
	jr nc,loc_1D2D	; 1D1B not referenced
	ld e,0a4h	; 1D1D not referenced
	add a,e	; 1D1F not referenced
	ld d,a	; 1D20 not referenced
	ld e,h	; 1D21 not referenced
	call Ym_WriteA	; 1D22 not referenced
	sub 004h	; 1D25 not referenced
	ld d,a	; 1D27 not referenced
	ld e,l	; 1D28 not referenced
	call Ym_WriteA	; 1D29 not referenced
	ret	; 1D2C not referenced
loc_1D2D:
	sub 002h	; 1D2D not referenced
	ld e,0a4h	; 1D2F not referenced
	add a,e	; 1D31 not referenced
	ld d,a	; 1D32 not referenced
	ld e,h	; 1D33 not referenced
	call Ym_WriteB	; 1D34 not referenced
	sub 004h	; 1D37 not referenced
	ld d,a	; 1D39 not referenced
	ld e,l	; 1D3A not referenced
	call Ym_WriteB	; 1D3B not referenced
	ret	; 1D3E not referenced
loc_1D3F:
	ld hl,0fadeh	; 1D3F not referenced
	cp 003h	; 1D42 not referenced
	jr c,loc_1D4B	; 1D44 not referenced
	ld hl,0fb65h	; 1D46 not referenced
	sub 002h	; 1D49 not referenced
loc_1D4B:
	ld e,a	; 1D4B not referenced
	ld d,000h	; 1D4C not referenced
	add hl,de	; 1D4E not referenced
	ld e,070h	; 1D4F not referenced
	ld d,000h	; 1D51 not referenced
	add hl,de	; 1D53 not referenced
	ld e,(hl)	; 1D54 not referenced
	inc hl	; 1D55 not referenced
	inc hl	; 1D56 not referenced
	inc hl	; 1D57 not referenced
	inc hl	; 1D58 not referenced
	ld d,(hl)	; 1D59 not referenced
	ex de,hl	; 1D5A not referenced
	ret	; 1D5B not referenced
loc_1D5C:
	push iy	; 1D5C
	ld a,(0fe3ch)	; 1D5E
	ld b,a	; 1D61
	call loc_1D82	; 1D62
	ld a,(iy+3)	; 1D65
	or a	; 1D68
	jr z,loc_1D7B	; 1D69
	ld (iy+14),a	; 1D6B
	ld (iy+8),000h	; 1D6E
	ld a,(iy+15)	; 1D72
	ld (iy+10),a	; 1D75
	pop iy	; 1D78
	ret	; 1D7A
loc_1D7B:
	set 3,(iy+8)	; 1D7B
	pop iy	; 1D7F
	ret	; 1D81
loc_1D82:
	ld iy,0fc83h	; 1D82
	ld de,00010h	; 1D86
loc_1D89:
	add iy,de	; 1D89
	djnz loc_1D89	; 1D8B
	ret	; 1D8D
loc_1D8E:
	ld a,(0fe33h)	; 1D8E
	or a	; 1D91
	jr nz,loc_1D9B	; 1D92
	ld a,(0fa88h)	; 1D94
	or a	; 1D97
	ret z	; 1D98
	jr loc_1DA0	; 1D99
loc_1D9B:
	ld a,(0fa89h)	; 1D9B
	or a	; 1D9E
	ret z	; 1D9F
loc_1DA0:
	ld a,(0faa2h)	; 1DA0
	or a	; 1DA3
	ret nz	; 1DA4
	ld a,(0fa9ch)	; 1DA5
	or a	; 1DA8
	ret z	; 1DA9
	cp 002h	; 1DAA
	jr z,loc_1DD7	; 1DAC
	ld a,(0faa3h)	; 1DAE
	dec a	; 1DB1
	ld (0faa3h),a	; 1DB2
	ret nz	; 1DB5
	ld a,(0fa9eh)	; 1DB6
	ld c,a	; 1DB9
	ld a,(0faa1h)	; 1DBA
	ld (0faa3h),a	; 1DBD
	ld a,(0fa9fh)	; 1DC0
	ld b,a	; 1DC3
	ld a,(0faa0h)	; 1DC4
	sub b	; 1DC7
	jr c,loc_1E00	; 1DC8
	cp c	; 1DCA
	jr c,loc_1E00	; 1DCB
	ld (0faa0h),a	; 1DCD
	ld d,01bh	; 1DD0
	ld e,a	; 1DD2
	call Ym_WriteA	; 1DD3
	ret	; 1DD6
loc_1DD7:
	ld a,(0faa3h)	; 1DD7
	dec a	; 1DDA
	ld (0faa3h),a	; 1DDB
	ret nz	; 1DDE
	ld a,(0fa9eh)	; 1DDF
	ld c,a	; 1DE2
	ld a,(0faa1h)	; 1DE3
	ld (0faa3h),a	; 1DE6
	ld a,(0fa9fh)	; 1DE9
	ld b,a	; 1DEC
	ld a,(0faa0h)	; 1DED
	add a,b	; 1DF0
	jr c,loc_1E00	; 1DF1
	cp c	; 1DF3
	jr nc,loc_1E00	; 1DF4
	ld (0faa0h),a	; 1DF6
	ld d,01bh	; 1DF9
	ld e,a	; 1DFB
	call Ym_WriteA	; 1DFC
	ret	; 1DFF
loc_1E00:
	ld a,(0fa9eh)	; 1E00
	ld d,01bh	; 1E03
	ld e,a	; 1E05
	call Ym_WriteA	; 1E06
	ld a,001h	; 1E09
	ld (0faa2h),a	; 1E0B
	ret	; 1E0E
loc_1E0F:
	ld a,(0fc38h)	; 1E0F
	or a	; 1E12
	jr nz,loc_1E22	; 1E13
	ld a,(0fe33h)	; 1E15
	or a	; 1E18
	jr nz,loc_1E22	; 1E19
	ld a,(0fa88h)	; 1E1B
	or a	; 1E1E
	ret z	; 1E1F
	jr loc_1E27	; 1E20
loc_1E22:
	ld a,(0fa89h)	; 1E22
	or a	; 1E25
	ret z	; 1E26
loc_1E27:
	ld a,(0fa9ch)	; 1E27
	or a	; 1E2A
	ret z	; 1E2B
	cp 002h	; 1E2C
	jr z,loc_1E33	; 1E2E
	ld a,b	; 1E30
	jr loc_1E3C	; 1E31
loc_1E33:
	ld a,(0fa9dh)	; 1E33
	ld d,01bh	; 1E36
	ld e,a	; 1E38
	call Ym_WriteA	; 1E39
loc_1E3C:
	ld (0faa0h),a	; 1E3C
	xor a	; 1E3F
	ld (0faa2h),a	; 1E40
	ld a,(0faa1h)	; 1E43
	ld (0faa3h),a	; 1E46
	ret	; 1E49
loc_1E4A:
	ld a,(0fe33h)	; 1E4A
	or a	; 1E4D
	jr nz,loc_1E57	; 1E4E
	ld a,(0fc36h)	; 1E50
	or a	; 1E53
	ret z	; 1E54
	jr loc_1E5C	; 1E55
loc_1E57:
	ld a,(0fc37h)	; 1E57
	or a	; 1E5A
	ret z	; 1E5B
loc_1E5C:
	ld a,(0fa8eh)	; 1E5C
	or a	; 1E5F
	ret nz	; 1E60
	ld de,(0fa96h)	; 1E61
	ld hl,00000h	; 1E65
	or a	; 1E68
	sbc hl,de	; 1E69
	ret z	; 1E6B
	ld a,(0fa90h)	; 1E6C
	or a	; 1E6F
	jr z,loc_1E7D	; 1E70
	ld a,(0fa91h)	; 1E72
	or a	; 1E75
	jr z,loc_1E7D	; 1E76
	dec a	; 1E78
	ld (0fa91h),a	; 1E79
	ret	; 1E7C
loc_1E7D:
	ld hl,(0fa8ch)	; 1E7D
	ld de,(0fa8ah)	; 1E80
	add hl,de	; 1E84
	ld d,019h	; 1E85
	ld e,l	; 1E87
	call Ym_WriteA	; 1E88
	ld d,01ah	; 1E8B
	ld e,h	; 1E8D
	call Ym_WriteA	; 1E8E
	ld hl,(0fa8ch)	; 1E91
	ld bc,(0fa96h)	; 1E94
	xor a	; 1E98
	ld (0fa99h),a	; 1E99
	ld a,(0fa95h)	; 1E9C
	or a	; 1E9F
	jp p,loc_1EB1	; 1EA0
	push hl	; 1EA3
	ld hl,00000h	; 1EA4
	sbc hl,bc	; 1EA7
	ld c,l	; 1EA9
	ld b,h	; 1EAA
	ld a,001h	; 1EAB
	ld (0fa99h),a	; 1EAD
	pop hl	; 1EB0
loc_1EB1:
	ld a,(0fa8fh)	; 1EB1
	cp 000h	; 1EB4
	jp z,loc_1F1F	; 1EB6
	cp 001h	; 1EB9
	jp z,loc_1F37	; 1EBB
	cp 003h	; 1EBE
	jp z,loc_1F59	; 1EC0
	cp 002h	; 1EC3
	jp z,loc_1F71	; 1EC5
	cp 004h	; 1EC8
	jp z,loc_1F83	; 1ECA
	cp 005h	; 1ECD
	jp z,loc_1EDA	; 1ECF
	ld a,(0fa98h)	; 1ED2
	or a	; 1ED5
	ret nz	; 1ED6
	jp loc_1EE0	; 1ED7
loc_1EDA:
	ld a,(0fa98h)	; 1EDA
	or a	; 1EDD
	jr nz,loc_1EF8	; 1EDE
loc_1EE0:
	add hl,bc	; 1EE0
	ld c,l	; 1EE1
	ld b,h	; 1EE2
	ld de,(0fa94h)	; 1EE3
	ld a,(0fa99h)	; 1EE7
	or a	; 1EEA
	call nz,loc_1C3B	; 1EEB
	sbc hl,de	; 1EEE
	call p,loc_1F98	; 1EF0
	ld (0fa8ch),bc	; 1EF3
	ret	; 1EF7
loc_1EF8:
	sbc hl,bc	; 1EF8
	ld c,l	; 1EFA
	ld b,h	; 1EFB
	ld de,(0fa92h)	; 1EFC
	ld a,(0fa99h)	; 1F00
	or a	; 1F03
	call nz,loc_1C3B	; 1F04
	sbc hl,de	; 1F07
	jp m,loc_1F11	; 1F09
	ld (0fa8ch),bc	; 1F0C
	ret	; 1F10
loc_1F11:
	ld a,001h	; 1F11
	ld (0fa8eh),a	; 1F13
	ld de,(0fa92h)	; 1F16
	ld (0fa8ch),de	; 1F1A
	ret	; 1F1E
loc_1F1F:
	add hl,bc	; 1F1F
	ld c,l	; 1F20
	ld b,h	; 1F21
	ld de,(0fa94h)	; 1F22
	ld a,(0fa99h)	; 1F26
	or a	; 1F29
	call nz,loc_1C3B	; 1F2A
	sbc hl,de	; 1F2D
	call p,loc_1F98	; 1F2F
	ld (0fa8ch),bc	; 1F32
	ret	; 1F36
loc_1F37:
	ld a,(0fa98h)	; 1F37
	or a	; 1F3A
	jr nz,loc_1F40	; 1F3B
	jp loc_1EE0	; 1F3D
loc_1F40:
	sbc hl,bc	; 1F40
	ld c,l	; 1F42
	ld b,h	; 1F43
	ld de,(0fa92h)	; 1F44
	ld a,(0fa99h)	; 1F48
	or a	; 1F4B
	call nz,loc_1C3B	; 1F4C
	sbc hl,de	; 1F4F
	jp m,loc_1F8F	; 1F51
	ld (0fa8ch),bc	; 1F54
	ret	; 1F58
loc_1F59:
	push de	; 1F59
	ld de,(0fa9ah)	; 1F5A
	ld a,(de)	; 1F5E
	inc e	; 1F5F
	ld (0fa9ah),de	; 1F60
	pop de	; 1F64
	bit 1,a	; 1F65
	ret nz	; 1F67
	ld a,(0fa98h)	; 1F68
	or a	; 1F6B
	jp z,loc_1EE0	; 1F6C
	jr loc_1F40	; 1F6F
loc_1F71:
	ld a,(0fa98h)	; 1F71
	or a	; 1F74
	jr nz,loc_1EF8	; 1F75
	ld a,001h	; 1F77
	ld (0fa98h),a	; 1F79
	ld hl,(0fa94h)	; 1F7C
	ld (0fa8ch),hl	; 1F7F
	ret	; 1F82
loc_1F83:
	ld a,(0fa98h)	; 1F83
	or a	; 1F86
	jr nz,loc_1F8C	; 1F87
	jp loc_1EE0	; 1F89
loc_1F8C:
	jp loc_1F11	; 1F8C
loc_1F8F:
	xor a	; 1F8F
	ld (0fa98h),a	; 1F90
	ld bc,(0fa92h)	; 1F93
	ret	; 1F97
loc_1F98:
	ld a,001h	; 1F98
	ld (0fa98h),a	; 1F9A
	ld bc,(0fa94h)	; 1F9D
	ret	; 1FA1
loc_1FA2:
	ld a,(0fa90h)	; 1FA2
	or a	; 1FA5
	ret z	; 1FA6
	dec a	; 1FA7
	ld (0fa91h),a	; 1FA8
	ld hl,00000h	; 1FAB
	ld (0fa8ch),hl	; 1FAE
	xor a	; 1FB1
	ld (0fa98h),a	; 1FB2
	ld (0fa8eh),a	; 1FB5
	ret	; 1FB8
loc_1FB9:
	ld a,(0fe33h)	; 1FB9
	or a	; 1FBC
	ret nz	; 1FBD
	ld a,(0fe21h)	; 1FBE
	or a	; 1FC1
	ret z	; 1FC2
	ld a,(0fe22h)	; 1FC3
	ld b,a	; 1FC6
	ld a,(0fe23h)	; 1FC7
	sub b	; 1FCA
	jr c,loc_1FDD	; 1FCB
	ld (0fe23h),a	; 1FCD
	push hl	; 1FD0
	ld hl,0fc8eh	; 1FD1
	ld (hl),a	; 1FD4
	pop hl	; 1FD5
	ld d,01bh	; 1FD6
	ld e,a	; 1FD8
	call Ym_WriteA	; 1FD9
	ret	; 1FDC
loc_1FDD:
	ld de,01b00h	; 1FDD
	call Ym_WriteA	; 1FE0
	xor a	; 1FE3
	ld (0fe23h),a	; 1FE4
	push hl	; 1FE7
	ld hl,0fc8eh	; 1FE8
	ld (hl),a	; 1FEB
	pop hl	; 1FEC
	ret	; 1FED
loc_1FEE:
	ld e,a	; 1FEE
	ld d,000h	; 1FEF
	ld hl,dat_200A	; 1FF1
	add hl,de	; 1FF4
	ld c,(hl)	; 1FF5
	ld a,b	; 1FF6
	add a,c	; 1FF7
	or a	; 1FF8
	jp m,loc_2001	; 1FF9
	ld e,a	; 1FFC
	ld d,000h	; 1FFD
	jr loc_2004	; 1FFF
loc_2001:
	ld e,a	; 2001
	ld d,0ffh	; 2002
loc_2004:
	ld hl,dat_2032	; 2004
	add hl,de	; 2007
	ld e,(hl)	; 2008
	ret	; 2009
dat_200A:
	defb 007h,001h,003h,000h,006h,008h,00ah,000h,000h,000h,009h,00bh,000h,002h,004h,005h	; 200A
	defb 0ach,0c1h,0cdh,0c2h,0ceh,0cfh,0c4h,0c0h,0c5h,0cah,0c6h,0cbh,0cch,0e1h,0edh,0e2h	; 201A
	defb 0eeh,0efh,0e4h,0e0h,0e5h,0eah,0e6h,0ebh	; 202A
dat_2032:
	defb 00ch,001h,00dh,002h,00eh,00fh,004h,000h,005h,00ah,006h,00bh,02ch,021h,02dh,022h	; 2032
	defb 02eh,02fh,024h,020h,025h,02ah,026h,02bh	; 2042
loc_204A:
	push af	; 204A
	push bc	; 204B
	push de	; 204C
	push hl	; 204D
	push ix	; 204E
	push iy	; 2050
	ld a,0ffh	; 2052
	ld (0fe31h),a	; 2054
	ld (0fe32h),a	; 2057
	ld (0fe24h),sp	; 205A
	in a,(006h)	; 205E
	ld (0fe37h),a	; 2060
	bit 7,a	; 2063
	call nz,AdpcmB_End	; 2065
	ld b,005h	; 2068
	ld a,(0fe37h)	; 206A
	bit 5,a	; 206D
	call nz,loc_02FC	; 206F
	ld b,004h	; 2072
	ld a,(0fe37h)	; 2074
	bit 4,a	; 2077
	call nz,loc_02FC	; 2079
	ld b,003h	; 207C
	ld a,(0fe37h)	; 207E
	bit 3,a	; 2081
	call nz,loc_02FC	; 2083
	ld b,002h	; 2086
	ld a,(0fe37h)	; 2088
	bit 2,a	; 208B
	call nz,loc_02FC	; 208D
	ld b,001h	; 2090
	ld a,(0fe37h)	; 2092
	bit 1,a	; 2095
	call nz,loc_02FC	; 2097
	ld b,000h	; 209A
	ld a,(0fe37h)	; 209C
	bit 0,a	; 209F
	call nz,loc_02FC	; 20A1
	in a,(004h)	; 20A4
	ld (0fe36h),a	; 20A6
	bit 1,a	; 20A9
	jp nz,loc_2162	; 20AB
	bit 0,a	; 20AE
	jr nz,loc_20B2	; 20B0
loc_20B2:
	xor a	; 20B2
	ld (0fe31h),a	; 20B3
	ld a,001h	; 20B6
	ld (0fc3bh),a	; 20B8
	call loc_131D	; 20BB
	call loc_1E4A	; 20BE
	call loc_1D8E	; 20C1
	call loc_1FB9	; 20C4
	ld a,001h	; 20C7
	call loc_1BAD	; 20C9
	ld a,002h	; 20CC
	call loc_1BAD	; 20CE
	ld a,003h	; 20D1
	call loc_1BAD	; 20D3
	ld a,004h	; 20D6
	call loc_1BAD	; 20D8
	ld a,(0fe1ch)	; 20DB
	or a	; 20DE
	jp z,loc_2112	; 20DF
	ld a,005h	; 20E2
	ld (0fe3ch),a	; 20E4
	ld ix,0fd9ch	; 20E7
	call loc_2253	; 20EB
	ld a,006h	; 20EE
	ld (0fe3ch),a	; 20F0
	ld ix,0fdach	; 20F3
	call loc_2253	; 20F7
	ld a,007h	; 20FA
	ld (0fe3ch),a	; 20FC
	ld ix,0fdbch	; 20FF
	call loc_2253	; 2103
	ld a,000h	; 2106
	ld (0fe3ch),a	; 2108
	ld ix,0fdcch	; 210B
	call loc_2253	; 210F
loc_2112:
	ld a,(0fbf3h)	; 2112
	or a	; 2115
	jr z,loc_2124	; 2116
	ld a,00bh	; 2118
	ld (0fe3ch),a	; 211A
	ld ix,0fdech	; 211D
	call loc_2253	; 2121
loc_2124:
	ld a,(0fbfdh)	; 2124
	or a	; 2127
	jr z,loc_2136	; 2128
	ld a,00ch	; 212A
	ld (0fe3ch),a	; 212C
	ld ix,0fdfch	; 212F
	call loc_2253	; 2133
loc_2136:
	ld a,(0fc07h)	; 2136
	or a	; 2139
	jr z,loc_2148	; 213A
	ld a,00dh	; 213C
	ld (0fe3ch),a	; 213E
	ld ix,0fe0ch	; 2141
	call loc_2253	; 2145
loc_2148:
	ld a,(0fc38h)	; 2148
	or a	; 214B
	jp z,loc_23E8	; 214C
	ld iy,0fac6h	; 214F
	ld a,00eh	; 2153
	ld (0fe3ch),a	; 2155
	ld ix,0fddch	; 2158
	call loc_2253	; 215C
	jp loc_23E8	; 215F
loc_2162:
	xor a	; 2162
	ld (0fe32h),a	; 2163
	ld (0fc3bh),a	; 2166
	ld a,(0fe2dh)	; 2169
	or a	; 216C
	jp z,loc_23E8	; 216D
	ld ix,0fcech	; 2170
	ld iy,0fabeh	; 2174
	ld a,(0fe27h)	; 2178
	or a	; 217B
	call nz,loc_1A17	; 217C
	ld a,001h	; 217F
	ld (0fe3ch),a	; 2181
	ld ix,0fcech	; 2184
	call loc_2253	; 2188
	ld a,(0fe27h)	; 218B
	or a	; 218E
	call nz,loc_1B00	; 218F
	ld a,002h	; 2192
	ld (0fe3ch),a	; 2194
	ld ix,0fcfch	; 2197
	call loc_2253	; 219B
	ld a,(0fe27h)	; 219E
	or a	; 21A1
	call nz,loc_1B00	; 21A2
	ld a,003h	; 21A5
	ld (0fe3ch),a	; 21A7
	ld ix,0fd0ch	; 21AA
	call loc_2253	; 21AE
	ld a,(0fe27h)	; 21B1
	or a	; 21B4
	call nz,loc_1B00	; 21B5
	ld a,004h	; 21B8
	ld (0fe3ch),a	; 21BA
	ld ix,0fd1ch	; 21BD
	call loc_2253	; 21C1
	ld a,(0fe27h)	; 21C4
	or a	; 21C7
	call nz,loc_1B00	; 21C8
	ld a,008h	; 21CB
	ld (0fe3ch),a	; 21CD
	ld ix,0fd2ch	; 21D0
	call loc_2253	; 21D4
	ld a,(0fe27h)	; 21D7
	or a	; 21DA
	call nz,loc_1B22	; 21DB
	ld a,009h	; 21DE
	ld (0fe3ch),a	; 21E0
	ld ix,0fd3ch	; 21E3
	call loc_2253	; 21E7
	ld a,(0fe27h)	; 21EA
	or a	; 21ED
	call nz,loc_1B22	; 21EE
	ld a,00ah	; 21F1
	ld (0fe3ch),a	; 21F3
	ld ix,0fd4ch	; 21F6
	call loc_2253	; 21FA
	ld a,(0fe27h)	; 21FD
	or a	; 2200
	call nz,loc_1B22	; 2201
	ld a,00bh	; 2204
	ld (0fe3ch),a	; 2206
	ld ix,0fd5ch	; 2209
	call loc_2253	; 220D
	ld a,(0fe27h)	; 2210
	or a	; 2213
	call nz,loc_1B22	; 2214
	ld a,00ch	; 2217
	ld (0fe3ch),a	; 2219
	ld ix,0fd6ch	; 221C
	call loc_2253	; 2220
	ld a,(0fe27h)	; 2223
	or a	; 2226
	call nz,loc_1B22	; 2227
	ld a,00dh	; 222A
	ld (0fe3ch),a	; 222C
	ld ix,0fd7ch	; 222F
	call loc_2253	; 2233
	ld a,(0fe27h)	; 2236
	or a	; 2239
	call nz,loc_1B22	; 223A
	ld a,00eh	; 223D
	ld (0fe3ch),a	; 223F
	ld ix,0fd8ch	; 2242
	call loc_2253	; 2246
	ld a,(0fe27h)	; 2249
	or a	; 224C
	call nz,loc_1B65	; 224D
	jp loc_23E8	; 2250
loc_2253:
	bit 0,(ix+1)	; 2253
	ret z	; 2257
	bit 0,(ix+0)	; 2258
	jp z,loc_226B	; 225C
	nop	; 225F
	bit 1,(ix+0)	; 2260
	jp nz,loc_2390	; 2264
	jp loc_23AC	; 2267
	defb 0c9h	; 226A
loc_226B:
	ld a,(ix+0)	; 226B
	and 008h	; 226E
	ld b,0f3h	; 2270
	or b	; 2272
	ld (ix+0),a	; 2273
	ld l,(ix+9)	; 2276
	ld h,(ix+10)	; 2279
	call Track_ReadByte	; 227C
	ld (ix+9),l	; 227F
	ld (ix+10),h	; 2282
	ld a,(0fe3ch)	; 2285
	or a	; 2288
	jp z,loc_22D6	; 2289
	cp 008h	; 228C
	jp nc,loc_22E3	; 228E
	call loc_2378	; 2291
	ld a,(0fe3ch)	; 2294
	cp 005h	; 2297
	jr nc,loc_22C8	; 2299
	ld a,(iy+1)	; 229B
	add a,(ix+2)	; 229E
	add a,(ix+3)	; 22A1
	jr c,loc_22AA	; 22A4
	cp 07fh	; 22A6
	jr c,loc_22AC	; 22A8
loc_22AA:
	ld a,07fh	; 22AA
loc_22AC:
	ld b,a	; 22AC
	ld a,(0fe3ch)	; 22AD
	call loc_2ADC	; 22B0
	bit 3,(ix+0)	; 22B3
	jr nz,loc_22C4	; 22B7
	push af	; 22B9
	push bc	; 22BA
	push de	; 22BB
	ld d,000h	; 22BC
	call loc_16C4	; 22BE
	pop de	; 22C1
	pop bc	; 22C2
	pop af	; 22C3
loc_22C4:
	call loc_13CF	; 22C4
	ret	; 22C7
loc_22C8:
	ld a,(ix+3)	; 22C8
	ld b,a	; 22CB
	ld a,(0fe3ch)	; 22CC
	call loc_2B68	; 22CF
	call loc_1465	; 22D2
	ret	; 22D5
loc_22D6:
	ld a,(ix+0)	; 22D6
	and 0f0h	; 22D9
	ld d,a	; 22DB
	ld e,(ix+13)	; 22DC
	call loc_14F6	; 22DF
	ret	; 22E2
loc_22E3:
	cp 00eh	; 22E3
	jp z,loc_2309	; 22E5
	ld a,(ix+0)	; 22E8
	and 0f0h	; 22EB
	ld d,a	; 22ED
	ld e,(ix+13)	; 22EE
	ld a,(ix+2)	; 22F1
	sub (ix+3)	; 22F4
	jr nc,loc_22FA	; 22F7
	xor a	; 22F9
loc_22FA:
	ld b,a	; 22FA
	ld a,(ix+1)	; 22FB
	and 0c0h	; 22FE
	or b	; 2300
	ld b,a	; 2301
	ld a,(0fe3ch)	; 2302
	call loc_154B	; 2305
	ret	; 2308
loc_2309:
	ld a,(ix+8)	; 2309
	cp 001h	; 230C
	jr nz,loc_2320	; 230E
	ld a,(ix+0)	; 2310
	and 0f0h	; 2313
	ld d,a	; 2315
	ld a,(ix+6)	; 2316
	ld e,(ix+13)	; 2319
	or e	; 231C
	ld e,a	; 231D
	jr loc_2323	; 231E
loc_2320:
	call loc_2378	; 2320
loc_2323:
	ld a,(iy+7)	; 2323
	add a,(ix+2)	; 2326
	sub (ix+3)	; 2329
	jr c,loc_2338	; 232C
	sub (ix+3)	; 232E
	jr c,loc_2338	; 2331
	sub (ix+3)	; 2333
	jr nc,loc_2339	; 2336
loc_2338:
	xor a	; 2338
loc_2339:
	ld b,a	; 2339
	ld a,(0fe21h)	; 233A
	or a	; 233D
	jr z,loc_2344	; 233E
	ld a,b	; 2340
	ld (0fe23h),a	; 2341
loc_2344:
	ld a,(0fe3ch)	; 2344
	bit 2,(ix+0)	; 2347
	jr nz,loc_2353	; 234B
	bit 3,(ix+0)	; 234D
	jr nz,loc_2367	; 2351
loc_2353:
	call loc_159F	; 2353
	bit 2,(ix+0)	; 2356
	ret nz	; 235A
	ld d,011h	; 235B
	ld a,(ix+1)	; 235D
	and 0c0h	; 2360
	ld e,a	; 2362
	call Ym_WriteA	; 2363
	ret	; 2366
loc_2367:
	ld d,005h	; 2367
	call loc_159F	; 2369
	ld d,011h	; 236C
	ld a,(ix+1)	; 236E
	and 0c0h	; 2371
	ld e,a	; 2373
	call Ym_WriteA	; 2374
	ret	; 2377
loc_2378:
	ld a,(ix+6)	; 2378
	ld b,(ix+7)	; 237B
	call loc_1FEE	; 237E
	ld a,(ix+0)	; 2381
	and 0f0h	; 2384
	ld d,a	; 2386
	ld a,(ix+14)	; 2387
	add a,(ix+13)	; 238A
	add a,e	; 238D
	ld e,a	; 238E
	ret	; 238F
loc_2390:
	dec (ix+4)	; 2390
	ret nz	; 2393
	res 1,(ix+0)	; 2394
	ld a,(ix+5)	; 2398
	or a	; 239B
	jr z,loc_23B0	; 239C
	bit 3,(ix+0)	; 239E
	ret nz	; 23A2
	ld a,(0fe3ch)	; 23A3
	ld d,000h	; 23A6
	call loc_16C4	; 23A8
	ret	; 23AB
loc_23AC:
	dec (ix+5)	; 23AC
	ret nz	; 23AF
loc_23B0:
	res 0,(ix+0)	; 23B0
	bit 3,(ix+0)	; 23B4
	jp nz,loc_226B	; 23B8
	ld a,(0fe3ch)	; 23BB
	cp 005h	; 23BE
	jp c,loc_23E1	; 23C0
loc_23C3:
	cp 00eh	; 23C3
	jp z,loc_226B	; 23C5
	cp 008h	; 23C8
	jr nc,loc_23D4	; 23CA
	ld d,000h	; 23CC
	call loc_16C4	; 23CE
	jp loc_226B	; 23D1
loc_23D4:
	cp 00eh	; 23D4
	jp c,loc_226B	; 23D6
	ld d,000h	; 23D9
	call loc_16C4	; 23DB
	jp loc_226B	; 23DE
loc_23E1:
	cp 001h	; 23E1
	jr c,loc_23C3	; 23E3
	jp loc_226B	; 23E5
loc_23E8:
	ld a,(0fe32h)	; 23E8
	or a	; 23EB
	jp nz,loc_23F5	; 23EC
	call loc_17B0	; 23EF
	jp loc_23F8	; 23F2
loc_23F5:
	call loc_17A9	; 23F5
loc_23F8:
	pop iy	; 23F8
	pop ix	; 23FA
	pop hl	; 23FC
	pop de	; 23FD
	pop bc	; 23FE
	pop af	; 23FF
	ei	; 2400
	ret	; 2401
; Track_ReadByte [C] reads the next byte of a track: length and note
Track_ReadByte:
	ld a,(0fe3ch)	; 2402
	ld b,a	; 2405
	ex af,af'	; 2406
	ld a,b	; 2407
	ex af,af'	; 2408
	ld a,(hl)	; 2409
	or a	; 240A
	jp z,loc_248B	; 240B
	cp 031h	; 240E
	jp c,loc_248F	; 2410
	cp 060h	; 2413
	jp c,loc_24FD	; 2415
	bit 7,a	; 2418
	jp nz,loc_2420	; 241A
	jp Track_ReadByte	; 241D
loc_2420:
	sub 080h	; 2420
	ex af,af'	; 2422
	ld c,a	; 2423
	ex af,af'	; 2424
	call Fm_LoadPatch	; 2425
	ld a,(0fe3ch)	; 2428
	call loc_19A7	; 242B
	inc hl	; 242E
	bit 7,(hl)	; 242F
	call nz,loc_2441	; 2431
	bit 7,(hl)	; 2434
	call nz,loc_2471	; 2436
	bit 7,(hl)	; 2439
	call nz,loc_2469	; 243B
	jp Track_ReadByte	; 243E
loc_2441:
	ld a,(0fe3ch)	; 2441
	cp 008h	; 2444
	jr nc,loc_2450	; 2446
	ld a,(hl)	; 2448
	sub 088h	; 2449
	ld (ix+2),a	; 244B
	inc hl	; 244E
	ret	; 244F
loc_2450:
	cp 00eh	; 2450
	jr z,loc_2461	; 2452
	ld a,(0fe27h)	; 2454
	or a	; 2457
	ret nz	; 2458
	ld a,(hl)	; 2459
	sub 080h	; 245A
	ld (ix+2),a	; 245C
	inc hl	; 245F
	ret	; 2460
loc_2461:
	ld a,(hl)	; 2461
	sub 0b8h	; 2462
	ld (ix+2),a	; 2464
	inc hl	; 2467
	ret	; 2468
loc_2469:
	ld a,(hl)	; 2469
	sub 0b8h	; 246A
	ld (ix+15),a	; 246C
	inc hl	; 246F
	ret	; 2470
loc_2471:
	ld a,(hl)	; 2471
	and 00fh	; 2472
	bit 0,a	; 2474
	jr z,loc_247E	; 2476
	and 00eh	; 2478
	neg	; 247A
	jr loc_2480	; 247C
loc_247E:
	and 00eh	; 247E
loc_2480:
	rrca	; 2480
	rrca	; 2481
	rrca	; 2482
	rrca	; 2483
	and 0f0h	; 2484
	ld (ix+14),a	; 2486
	inc hl	; 2489
	ret	; 248A
loc_248B:
	inc hl	; 248B
	ld a,(hl)	; 248C
	jr loc_248F	; 248D
loc_248F:
	ex af,af'	; 248F
	ld a,(0fe3ch)	; 2490
	ex af,af'	; 2493
	call Track_SetLength	; 2494
	ld (ix+4),b	; 2497
	ld (ix+5),a	; 249A
	inc hl	; 249D
	ld a,(hl)	; 249E
	bit 6,a	; 249F
	jr nz,loc_24E5	; 24A1
	bit 7,a	; 24A3
	jr z,loc_24AD	; 24A5
	res 3,(ix+0)	; 24A7
	jr loc_24B1	; 24AB
loc_24AD:
	set 3,(ix+0)	; 24AD
loc_24B1:
	ld a,(0fe3ch)	; 24B1
	cp 00eh	; 24B4
	jr nz,loc_24BC	; 24B6
	xor a	; 24B8
	ld (0fe21h),a	; 24B9
loc_24BC:
	ld a,(hl)	; 24BC
	and 03fh	; 24BD
	ld (ix+3),a	; 24BF
	inc hl	; 24C2
	ld a,(0fe3ch)	; 24C3
	or a	; 24C6
	jr z,loc_24DB	; 24C7
	cp 008h	; 24C9
	jr nc,loc_24DB	; 24CB
loc_24CD:
	ld a,(hl)	; 24CD
	and 00fh	; 24CE
	ld (ix+6),a	; 24D0
	ld a,(hl)	; 24D3
	and 0f0h	; 24D4
	ld (ix+13),a	; 24D6
	inc hl	; 24D9
	ret	; 24DA
loc_24DB:
	cp 00eh	; 24DB
	jr z,loc_24CD	; 24DD
	ld a,(hl)	; 24DF
	ld (ix+13),a	; 24E0
	inc hl	; 24E3
	ret	; 24E4
loc_24E5:
	ld a,(0fe3ch)	; 24E5
	cp 00eh	; 24E8
	jr nz,loc_24F0	; 24EA
	xor a	; 24EC
	ld (0fe21h),a	; 24ED
loc_24F0:
	ld a,00fh	; 24F0
	and (ix+0)	; 24F2
	or 004h	; 24F5
	ld (ix+0),a	; 24F7
	inc hl	; 24FA
	inc hl	; 24FB
	ret	; 24FC
loc_24FD:
	sub 030h	; 24FD
	inc hl	; 24FF
	exx	; 2500
	ld hl,Track_ReadByte	; 2501
	push hl	; 2504
	ld e,a	; 2505
	add a,a	; 2506
	add a,e	; 2507
	ld e,a	; 2508
	ld d,000h	; 2509
	ld hl,MusicOpcodeTable	; 250B
	add hl,de	; 250E
	jp (hl)	; 250F
; MusicOpcodeTable [C] 48 jp instructions: bytes $30 to $5F of the music data
MusicOpcodeTable:
	jp loc_25A0	; 2510
	jp Music31_Repeat	; 2513
	jp Music31_Repeat	; 2516
	jp Music33_Tempo	; 2519
	jp Music34_RepeatEnd	; 251C
	jp Music35_Call	; 251F
	jp Music36_Return	; 2522
	jp Music37_TimerA	; 2525
	jp Music34_RepeatEnd	; 2528
	jp Music39_Jump	; 252B
	jp Music3A_Transpose	; 252E
	jp Music3B_Effect	; 2531
	jp loc_25A0	; 2534
	jp Music3D_Gate	; 2537
	jp loc_25A0	; 253A
	jp Music3F_Fade	; 253D
	jp Music40_End	; 2540
	jp Music41_Halt	; 2543
	jp Music42_Restart	; 2546
	jp Music43_VoiceB	; 2549
	jp Music44_Side	; 254C
	jp Music45_Clear	; 254F
	jp Music46_SampleB	; 2552
	jp Music47_NextTune	; 2555
	jp loc_25A0	; 2558
	jp loc_25A0	; 255B
	jp loc_25A0	; 255E
	jp Music4B_VibratoB	; 2561
	jp Music4C_VibratoBOn	; 2564
	jp loc_2853	; 2567
	jp Music4E_Lfo	; 256A
	jp loc_2785	; 256D
	jp Music50_ChipWrite	; 2570
	jp loc_2775	; 2573
	jp loc_27A9	; 2576
	jp loc_275D	; 2579
	jp loc_2725	; 257C
	jp loc_270B	; 257F
	jp Music56_Volume	; 2582
	jp loc_26B5	; 2585
	jp loc_26A2	; 2588
	jp loc_2681	; 258B
	jp loc_262B	; 258E
	jp loc_2621	; 2591
	jp loc_261A	; 2594
	jp loc_2613	; 2597
	jp loc_260C	; 259A
	jp loc_25A2	; 259D
loc_25A0:
	exx	; 25A0
	ret	; 25A1
loc_25A2:
	exx	; 25A2
	push ix	; 25A3
	ld a,(0fe3ch)	; 25A5
	cp 005h	; 25A8
	jr z,loc_25D6	; 25AA
	cp 006h	; 25AC
	jr z,loc_25C6	; 25AE
	cp 007h	; 25B0
	jp nz,loc_2605	; 25B2
	ld ix,0f81ch	; 25B5
	xor a	; 25B9
	cp (ix+0)	; 25BA
	jp nz,loc_2608	; 25BD
	ld de,(0f804h)	; 25C0
	jr loc_25E4	; 25C4
loc_25C6:
	ld ix,0f811h	; 25C6
	xor a	; 25CA
	cp (ix+0)	; 25CB
	jr nz,loc_2608	; 25CE
	ld de,(0f802h)	; 25D0
	jr loc_25E4	; 25D4
loc_25D6:
	ld ix,0f806h	; 25D6
	xor a	; 25DA
	cp (ix+0)	; 25DB
	jr nz,loc_2608	; 25DE
	ld de,(0f800h)	; 25E0
loc_25E4:
	xor a	; 25E4
	ld (0fe42h),a	; 25E5
	ld (0fe43h),a	; 25E8
	ld (ix+0),0ffh	; 25EB
	ld (ix+1),e	; 25EF
	ld (ix+2),d	; 25F2
	ld a,(hl)	; 25F5
	ld (ix+7),a	; 25F6
	ld (ix+8),a	; 25F9
	inc hl	; 25FC
	ld (ix+3),000h	; 25FD
	ld (ix+4),000h	; 2601
loc_2605:
	pop ix	; 2605
	ret	; 2607
loc_2608:
	inc hl	; 2608
	pop ix	; 2609
	ret	; 260B
loc_260C:
	exx	; 260C
	ld a,(hl)	; 260D
	ld (0fe22h),a	; 260E
	inc hl	; 2611
	ret	; 2612
loc_2613:
	exx	; 2613
	ld a,(hl)	; 2614
	ld (0fc37h),a	; 2615
	inc hl	; 2618
	ret	; 2619
loc_261A:
	exx	; 261A
	ld a,(hl)	; 261B
	ld (0fa89h),a	; 261C
	inc hl	; 261F
	ret	; 2620
loc_2621:
	exx	; 2621
	ld a,(hl)	; 2622
	ld (0fc3ch),a	; 2623
	ld (0fa88h),a	; 2626
	inc hl	; 2629
	ret	; 262A
loc_262B:
	exx	; 262B
	ld a,(0fe3ch)	; 262C
	cp 00bh	; 262F
	jr z,loc_263B	; 2631
	cp 00ch	; 2633
	jr z,loc_2653	; 2635
	cp 00dh	; 2637
	jr z,loc_266A	; 2639
loc_263B:
	xor a	; 263B
	ld (0fbf3h),a	; 263C
	ld de,00088h	; 263F
	call Ym_WriteB	; 2642
	ld de,01c08h	; 2645
	call Ym_WriteA	; 2648
	ld de,01c00h	; 264B
	call Ym_WriteA	; 264E
	ret	; 2651
	defb 0c9h	; 2652
loc_2653:
	xor a	; 2653
	ld (0fbfdh),a	; 2654
	ld de,00090h	; 2657
	call Ym_WriteB	; 265A
	ld de,01c10h	; 265D
	call Ym_WriteA	; 2660
	ld de,01c00h	; 2663
	call Ym_WriteA	; 2666
	ret	; 2669
loc_266A:
	xor a	; 266A
	ld (0fc07h),a	; 266B
	ld de,000a0h	; 266E
	call Ym_WriteB	; 2671
	ld de,01c20h	; 2674
	call Ym_WriteA	; 2677
	ld de,01c00h	; 267A
	call Ym_WriteA	; 267D
	ret	; 2680
loc_2681:
	exx	; 2681
	xor a	; 2682
	ld (0fc38h),a	; 2683
	ld (0fe33h),a	; 2686
	ld de,01001h	; 2689
	call Ym_WriteA	; 268C
	ld de,01c80h	; 268F
	call Ym_WriteA	; 2692
	ld de,01c00h	; 2695
	call Ym_WriteA	; 2698
	ld de,01000h	; 269B
	call Ym_WriteA	; 269E
	ret	; 26A1
loc_26A2:
	exx	; 26A2
	ld a,(0fc38h)	; 26A3
	or a	; 26A6
	jr nz,loc_26AF	; 26A7
	ld a,(hl)	; 26A9
	ld (0fc34h),a	; 26AA
	inc hl	; 26AD
	ret	; 26AE
loc_26AF:
	ld a,(hl)	; 26AF
	ld (0fc35h),a	; 26B0
	inc hl	; 26B3
	ret	; 26B4
loc_26B5:
	exx	; 26B5
	ld a,(0fc3bh)	; 26B6
	or a	; 26B9
	jr nz,loc_26E1	; 26BA
	ld a,001h	; 26BC
	ld (0fc34h),a	; 26BE
	ld a,(0fc38h)	; 26C1
	or a	; 26C4
	jr nz,loc_26E8	; 26C5
loc_26C7:
	ld a,(hl)	; 26C7
	ld (0fa9ch),a	; 26C8
	inc hl	; 26CB
	ld a,(hl)	; 26CC
	ld (0faa1h),a	; 26CD
	inc hl	; 26D0
	ld a,(hl)	; 26D1
	ld (0fa9dh),a	; 26D2
	inc hl	; 26D5
	ld a,(hl)	; 26D6
	ld (0fa9eh),a	; 26D7
	inc hl	; 26DA
	ld a,(hl)	; 26DB
	ld (0fa9fh),a	; 26DC
	inc hl	; 26DF
	ret	; 26E0
loc_26E1:
	ld a,001h	; 26E1
	ld (0fc35h),a	; 26E3
	jr loc_26C7	; 26E6
loc_26E8:
	ld a,(hl)	; 26E8
	ld (0fab6h),a	; 26E9
	inc hl	; 26EC
	ld a,(hl)	; 26ED
	ld (0fabbh),a	; 26EE
	inc hl	; 26F1
	ld a,(hl)	; 26F2
	ld (0fab7h),a	; 26F3
	inc hl	; 26F6
	ld a,(hl)	; 26F7
	ld (0fab8h),a	; 26F8
	inc hl	; 26FB
	ld a,(hl)	; 26FC
	ld (0fab9h),a	; 26FD
	inc hl	; 2700
	ret	; 2701
; Music56_Volume [C] 1 byte: volume + $80
Music56_Volume:
	exx	; 2702
	ld a,(hl)	; 2703
	sub 080h	; 2704
	ld (ix+2),a	; 2706
	inc hl	; 2709
	ret	; 270A
loc_270B:
	exx	; 270B
	ld a,(0fe44h)	; 270C
	cp 004h	; 270F
	jr nz,loc_2717	; 2711
	xor a	; 2713
	ld (0fe44h),a	; 2714
loc_2717:
	xor a	; 2717
	ld (0fe1ch),a	; 2718
	call Ssg_AllOff	; 271B
	ld sp,(0fe24h)	; 271E
	jp loc_23E8	; 2722
loc_2725:
	exx	; 2725
	ld a,(hl)	; 2726
	push hl	; 2727
	push ix	; 2728
	push iy	; 272A
	call loc_092D	; 272C
	pop iy	; 272F
	pop ix	; 2731
	pop hl	; 2733
	inc hl	; 2734
	ret	; 2735
; Music33_Tempo [C] 1 byte: timer B of the YM2610
Music33_Tempo:
	exx	; 2736
	ld a,(hl)	; 2737
	exx	; 2738
	call Tempo_Set	; 2739
	exx	; 273C
	inc hl	; 273D
	ret	; 273E
; Music37_TimerA [C] 2 bytes: registers $25 and $24
Music37_TimerA:
	exx	; 273F
	push ix	; 2740
	ld ix,0faceh	; 2742
	ld e,(hl)	; 2746
	ld d,025h	; 2747
	call Ym_WriteA	; 2749
	ld (ix+5),e	; 274C
	inc hl	; 274F
	ld e,(hl)	; 2750
	ld d,024h	; 2751
	call Ym_WriteA	; 2753
	ld (ix+4),e	; 2756
	inc hl	; 2759
	pop ix	; 275A
	ret	; 275C
loc_275D:
	exx	; 275D
	ld a,(hl)	; 275E
	ld e,a	; 275F
	ld d,00dh	; 2760
	call Ym_WriteA	; 2762
	inc hl	; 2765
	ld e,(hl)	; 2766
	ld d,00bh	; 2767
	call Ym_WriteA	; 2769
	inc hl	; 276C
	ld e,(hl)	; 276D
	ld d,00ch	; 276E
	call Ym_WriteA	; 2770
	inc hl	; 2773
	ret	; 2774
loc_2775:
	exx	; 2775
	ld a,(hl)	; 2776
	ld (0fe1eh),a	; 2777
	inc hl	; 277A
	ret	; 277B
; Music50_ChipWrite [C] 2 bytes: register and value
Music50_ChipWrite:
	exx	; 277C
	ld d,(hl)	; 277D
	inc hl	; 277E
	ld e,(hl)	; 277F
	inc hl	; 2780
	call Ym_WriteA	; 2781
	ret	; 2784
loc_2785:
	exx	; 2785
	ld a,(hl)	; 2786
	push af	; 2787
	exx	; 2788
	ld hl,0fc3dh	; 2789
	ld a,(0fe3ch)	; 278C
	dec a	; 278F
	ld e,a	; 2790
	ld d,000h	; 2791
	add hl,de	; 2793
	pop af	; 2794
	ld (hl),a	; 2795
	exx	; 2796
	inc hl	; 2797
	ret	; 2798
; Music4E_Lfo [C] 1 byte: register $22 of the YM2610
Music4E_Lfo:
	exx	; 2799
	ld e,(hl)	; 279A
	ld d,022h	; 279B
	call Ym_WriteA	; 279D
	inc hl	; 27A0
	ret	; 27A1
; Music4C_VibratoBOn [C] 1 byte
Music4C_VibratoBOn:
	exx	; 27A2
	ld a,(hl)	; 27A3
	ld (0fc36h),a	; 27A4
	inc hl	; 27A7
	ret	; 27A8
loc_27A9:
	exx	; 27A9
	ld a,(hl)	; 27AA
	ld (0fc37h),a	; 27AB
	inc hl	; 27AE
	ret	; 27AF
; Music4B_VibratoB [C] 8 bytes: vibrato of the ADPCM-B notes
Music4B_VibratoB:
	exx	; 27B0
	ld a,(0fc3bh)	; 27B1
	or a	; 27B4
	jr nz,loc_27E5	; 27B5
	ld a,001h	; 27B7
	ld (0fc34h),a	; 27B9
	ld a,(0fc38h)	; 27BC
	or a	; 27BF
	jr nz,loc_27EC	; 27C0
loc_27C2:
	ld a,(hl)	; 27C2
	ld (0fa90h),a	; 27C3
	inc hl	; 27C6
	ld a,(hl)	; 27C7
	ld (0fa8fh),a	; 27C8
	inc hl	; 27CB
	ld e,(hl)	; 27CC
	inc hl	; 27CD
	ld d,(hl)	; 27CE
	inc hl	; 27CF
	ld (0fa92h),de	; 27D0
	ld e,(hl)	; 27D4
	inc hl	; 27D5
	ld d,(hl)	; 27D6
	inc hl	; 27D7
	ld (0fa94h),de	; 27D8
	ld e,(hl)	; 27DC
	inc hl	; 27DD
	ld d,(hl)	; 27DE
	inc hl	; 27DF
	ld (0fa96h),de	; 27E0
	ret	; 27E4
loc_27E5:
	ld a,001h	; 27E5
	ld (0fc35h),a	; 27E7
	jr loc_27C2	; 27EA
loc_27EC:
	ld a,(hl)	; 27EC
	ld (0faaah),a	; 27ED
	inc hl	; 27F0
	ld a,(hl)	; 27F1
	ld (0faa9h),a	; 27F2
	inc hl	; 27F5
	ld e,(hl)	; 27F6
	inc hl	; 27F7
	ld d,(hl)	; 27F8
	inc hl	; 27F9
	ld (0faach),de	; 27FA
	ld e,(hl)	; 27FE
	inc hl	; 27FF
	ld d,(hl)	; 2800
	inc hl	; 2801
	ld (0faaeh),de	; 2802
	ld e,(hl)	; 2806
	inc hl	; 2807
	ld d,(hl)	; 2808
	inc hl	; 2809
	ld (0fab0h),de	; 280A
	ret	; 280E
; Music47_NextTune [C] 1 byte: code of the tune to start
Music47_NextTune:
	exx	; 280F
	ld a,(hl)	; 2810
	call loc_104E	; 2811
	ld sp,(0fe24h)	; 2814
	jp loc_23E8	; 2818
; Music46_SampleB [C] 1 byte: sample of the ADPCM-B notes
Music46_SampleB:
	exx	; 281B
	ld a,(hl)	; 281C
	cp 040h	; 281D
	jr c,loc_282B	; 281F
	cp 080h	; 2821
	jr c,loc_2832	; 2823
	cp 0c0h	; 2825
	jr c,loc_2843	; 2827
	inc hl	; 2829
	ret	; 282A
loc_282B:
	ld a,001h	; 282B
	ld (ix+8),a	; 282D
	inc hl	; 2830
	ret	; 2831
loc_2832:
	sub 040h	; 2832
	push hl	; 2834
	call loc_1741	; 2835
	ld (0fe40h),a	; 2838
	ld a,002h	; 283B
	ld (ix+8),a	; 283D
	pop hl	; 2840
	inc hl	; 2841
	ret	; 2842
loc_2843:
	sub 080h	; 2843
	push hl	; 2845
	call loc_1734	; 2846
	ld (0fe40h),hl	; 2849
	xor a	; 284C
	ld (ix+8),a	; 284D
	pop hl	; 2850
	inc hl	; 2851
	ret	; 2852
loc_2853:
	ld hl,0fc0ah	; 2853
	ld de,00007h	; 2856
	ld b,006h	; 2859
loc_285B:
	ld (hl),000h	; 285B
	add hl,de	; 285D
	djnz loc_285B	; 285E
	exx	; 2860
	ret	; 2861
; Music45_Clear [C] clears $FC41
Music45_Clear:
	exx	; 2862
	xor a	; 2863
	ld (0fc41h),a	; 2864
	ret	; 2867
; Music44_Side [C] 1 byte: left, right or both
Music44_Side:
	ld a,(0fe3ch)	; 2868
	cp 005h	; 286B
	jr c,loc_287C	; 286D
	cp 008h	; 286F
	jp c,loc_2905	; 2871
	cp 00eh	; 2874
	jp c,loc_28C0	; 2876
	jp loc_28F3	; 2879
loc_287C:
	cp 003h	; 287C
	jr nc,loc_2892	; 287E
	ld l,0b4h	; 2880
	add a,l	; 2882
	ld c,a	; 2883
	ld l,a	; 2884
	ld h,000h	; 2885
	ld de,0faaeh	; 2887
	call loc_28A6	; 288A
	call Ym_WriteA	; 288D
	exx	; 2890
	ret	; 2891
loc_2892:
	sub 002h	; 2892
	ld l,0b4h	; 2894
	add a,l	; 2896
	ld c,a	; 2897
	ld l,a	; 2898
	ld h,000h	; 2899
	ld de,0fb35h	; 289B
	call loc_28A6	; 289E
	call Ym_WriteB	; 28A1
	exx	; 28A4
	ret	; 28A5
loc_28A6:
	add hl,de	; 28A6
	ld a,03fh	; 28A7
	and (hl)	; 28A9
	ld (hl),a	; 28AA
	exx	; 28AB
	ld a,(hl)	; 28AC
	and 003h	; 28AD
	rrca	; 28AF
	rrca	; 28B0
	inc hl	; 28B1
	exx	; 28B2
	ld e,a	; 28B3
	or (ix+1)	; 28B4
	ld (ix+1),a	; 28B7
	ld a,e	; 28BA
	or (hl)	; 28BB
	ld (hl),a	; 28BC
	ld d,c	; 28BD
	ld e,a	; 28BE
	ret	; 28BF
loc_28C0:
	push iy	; 28C0
	sub 008h	; 28C2
	ld d,000h	; 28C4
	ld e,a	; 28C6
	ld iy,0fc53h	; 28C7
	add iy,de	; 28CB
	ld c,008h	; 28CD
	add a,c	; 28CF
	ld d,a	; 28D0
	ld a,(iy+8)	; 28D1
	and 01fh	; 28D4
	ld b,a	; 28D6
	exx	; 28D7
	ld a,(hl)	; 28D8
	inc hl	; 28D9
	rrca	; 28DA
	rrca	; 28DB
	and 0c0h	; 28DC
	ld e,a	; 28DE
	ld a,03fh	; 28DF
	and (ix+1)	; 28E1
	or e	; 28E4
	ld (ix+1),a	; 28E5
	ld a,e	; 28E8
	exx	; 28E9
	or b	; 28EA
	ld e,a	; 28EB
	ld (iy+8),e	; 28EC
	exx	; 28EF
	pop iy	; 28F0
	ret	; 28F2
loc_28F3:
	exx	; 28F3
	ld a,(ix+1)	; 28F4
	and 03fh	; 28F7
	ld b,a	; 28F9
	ld a,(hl)	; 28FA
	rrca	; 28FB
	rrca	; 28FC
	and 0c0h	; 28FD
	or b	; 28FF
	ld (ix+1),a	; 2900
	inc hl	; 2903
	ret	; 2904
loc_2905:
	exx	; 2905
	inc hl	; 2906
	ret	; 2907
; Music41_Halt [C] stops the Z80
Music41_Halt:
	exx	; 2908
	di	; 2909
	halt	; 290A
	ret	; 290B
; Music40_End [C] end of the tune
Music40_End:
	exx	; 290C
loc_290D:
	xor a	; 290D
	ld (0fe2dh),a	; 290E
	ld (0fe2ch),a	; 2911
	call Fm_AllOff	; 2914
	ld a,(0fe33h)	; 2917
	or a	; 291A
	jr nz,loc_292F	; 291B
	ld de,01001h	; 291D
	call Ym_WriteA	; 2920
	ld de,01000h	; 2923
	call Ym_WriteA	; 2926
	ld de,00087h	; 2929
	call Ym_WriteB	; 292C
loc_292F:
	ld d,001h	; 292F
	ld e,03fh	; 2931
	call Ym_WriteB	; 2933
	call Bank_SetDefault	; 2936
	ld sp,(0fe24h)	; 2939
	jp loc_23E8	; 293D
; Music42_Restart [C] back to the first byte of the track
Music42_Restart:
	exx	; 2940
	ld l,(ix+11)	; 2941
	ld h,(ix+12)	; 2944
	ld (ix+9),l	; 2947
	ld (ix+10),h	; 294A
	ret	; 294D
; Music39_Jump [C] 2 bytes: address; ends most looping tunes
Music39_Jump:
	exx	; 294E
	ld e,(hl)	; 294F
	inc hl	; 2950
	ld h,(hl)	; 2951
	ld l,e	; 2952
	ret	; 2953
; Music31_Repeat [C] start of a passage played n times; 1 byte: n
Music31_Repeat:
	ld hl,0f827h	; 2954
	call loc_296D	; 2957
	exx	; 295A
	ld a,(hl)	; 295B
	inc hl	; 295C
	push hl	; 295D
	exx	; 295E
	ld c,a	; 295F
	inc (hl)	; 2960
	ld a,(hl)	; 2961
	call loc_29A4	; 2962
	pop de	; 2965
	ld (hl),c	; 2966
	inc hl	; 2967
	ld (hl),e	; 2968
	inc hl	; 2969
	ld (hl),d	; 296A
	exx	; 296B
	ret	; 296C
loc_296D:
	ld a,(0fc3bh)	; 296D
	or a	; 2970
	jr nz,loc_297F	; 2971
	ld a,(0fe3ch)	; 2973
loc_2976:
	add a,a	; 2976
	add a,a	; 2977
	add a,a	; 2978
	add a,a	; 2979
	ld e,a	; 297A
	ld d,000h	; 297B
	add hl,de	; 297D
	ret	; 297E
loc_297F:
	ld a,(0fe3ch)	; 297F
	cp 00dh	; 2982
	jr z,loc_2998	; 2984
	cp 00ch	; 2986
	jr z,loc_299C	; 2988
	cp 00bh	; 298A
	jr z,loc_29A0	; 298C
	cp 010h	; 298E
	jr z,loc_2994	; 2990
	jr loc_2976	; 2992
loc_2994:
	ld a,010h	; 2994
	jr loc_2976	; 2996
loc_2998:
	ld a,00fh	; 2998
	jr loc_2976	; 299A
loc_299C:
	ld a,011h	; 299C
	jr loc_2976	; 299E
loc_29A0:
	ld a,012h	; 29A0
	jr loc_2976	; 29A2
loc_29A4:
	ld e,a	; 29A4
	add a,a	; 29A5
	add a,e	; 29A6
	ld e,a	; 29A7
	ld d,000h	; 29A8
	add hl,de	; 29AA
	ret	; 29AB
; Music34_RepeatEnd [C] end of the passage
Music34_RepeatEnd:
	ld hl,0f827h	; 29AC
	call loc_296D	; 29AF
	ld a,(hl)	; 29B2
	ld b,h	; 29B3
	ld c,l	; 29B4
	call loc_29A4	; 29B5
	dec (hl)	; 29B8
	jr z,loc_29C3	; 29B9
	inc hl	; 29BB
	ld e,(hl)	; 29BC
	inc hl	; 29BD
	ld d,(hl)	; 29BE
	push de	; 29BF
	exx	; 29C0
	pop hl	; 29C1
	ret	; 29C2
loc_29C3:
	ld h,b	; 29C3
	ld l,c	; 29C4
	dec (hl)	; 29C5
	exx	; 29C6
	ret	; 29C7
; Music35_Call [C] plays a passage kept elsewhere; 2 bytes: address
Music35_Call:
	ld hl,0f957h	; 29C8
	call loc_296D	; 29CB
	inc (hl)	; 29CE
	ld a,(hl)	; 29CF
	call loc_29A4	; 29D0
	exx	; 29D3
	ld e,(hl)	; 29D4
	inc hl	; 29D5
	ld d,(hl)	; 29D6
	inc hl	; 29D7
	ex de,hl	; 29D8
	push de	; 29D9
	exx	; 29DA
	pop de	; 29DB
	ld (hl),e	; 29DC
	inc hl	; 29DD
	ld (hl),d	; 29DE
	exx	; 29DF
	ret	; 29E0
; Music36_Return [C] end of a passage that was called
Music36_Return:
	exx	; 29E1
	push hl	; 29E2
	ld hl,0f957h	; 29E3
	call loc_296D	; 29E6
	ld a,(hl)	; 29E9
	or a	; 29EA
	jr z,loc_29F7	; 29EB
	dec (hl)	; 29ED
	call loc_29A4	; 29EE
	ld e,(hl)	; 29F1
	inc hl	; 29F2
	ld h,(hl)	; 29F3
	ld l,e	; 29F4
	pop de	; 29F5
	ret	; 29F6
loc_29F7:
	pop hl	; 29F7
	ret	; 29F8
; Music3B_Effect [C] 1 byte: number in EffectBank18
Music3B_Effect:
	exx	; 29F9
	push ix	; 29FA
	push iy	; 29FC
	push hl	; 29FE
	ld a,(hl)	; 29FF
	call PlayEffectBank18	; 2A00
	pop hl	; 2A03
	pop iy	; 2A04
	pop ix	; 2A06
	inc hl	; 2A08
	ret	; 2A09
; Music43_VoiceB [C] 1 byte: number in VoiceBank19
Music43_VoiceB:
	exx	; 2A0A
	push ix	; 2A0B
	push iy	; 2A0D
	push hl	; 2A0F
	ld a,(hl)	; 2A10
	call loc_051C	; 2A11
	pop hl	; 2A14
	pop iy	; 2A15
	pop ix	; 2A17
	inc hl	; 2A19
	ret	; 2A1A
; Music3D_Gate [C] 1 byte: row of GateTable
Music3D_Gate:
	exx	; 2A1B
	ld b,(hl)	; 2A1C
	ld a,(0fe3ch)	; 2A1D
	call loc_2A7C	; 2A20
	inc hl	; 2A23
	ret	; 2A24
; Music3F_Fade [C] 1 byte: speed
Music3F_Fade:
	exx	; 2A25
	ld a,001h	; 2A26
	ld (0fe27h),a	; 2A28
	ld a,(hl)	; 2A2B
	ld (iy+2),a	; 2A2C
	inc hl	; 2A2F
	ret	; 2A30
; Music3A_Transpose [C] 1 byte: semitones + $88
Music3A_Transpose:
	exx	; 2A31
	ld a,(hl)	; 2A32
	sub 088h	; 2A33
	ld (ix+7),a	; 2A35
	inc hl	; 2A38
	ret	; 2A39
; Track_SetLength [C] length of a note in ticks
Track_SetLength:
	push hl	; 2A3A
	ld c,a	; 2A3B
	rrca	; 2A3C
	rrca	; 2A3D
	rrca	; 2A3E
	and 01fh	; 2A3F
	push af	; 2A41
	ld hl,0fcddh	; 2A42
	ex af,af'	; 2A45
	ld e,a	; 2A46
	ld d,000h	; 2A47
	ex af,af'	; 2A49
	add hl,de	; 2A4A
	ld b,(hl)	; 2A4B
	ld a,007h	; 2A4C
	cp b	; 2A4E
	jp z,loc_2A76	; 2A4F
	pop af	; 2A52
	ld d,c	; 2A53
	or a	; 2A54
	jr z,loc_2A63	; 2A55
	inc b	; 2A57
	ld e,000h	; 2A58
	ld c,a	; 2A5A
loc_2A5B:
	add a,e	; 2A5B
	ld e,c	; 2A5C
	djnz loc_2A5B	; 2A5D
	ld b,a	; 2A5F
	ld a,d	; 2A60
	jr loc_2A79	; 2A61
loc_2A63:
	ld a,c	; 2A63
	ld e,b	; 2A64
	ld d,000h	; 2A65
	ld hl,GateTable	; 2A67
	add hl,de	; 2A6A
	add a,a	; 2A6B
	add a,a	; 2A6C
	add a,a	; 2A6D
	ld e,a	; 2A6E
	ld d,000h	; 2A6F
	add hl,de	; 2A71
	ld b,(hl)	; 2A72
	ld a,c	; 2A73
	jr loc_2A79	; 2A74
loc_2A76:
	pop af	; 2A76
	ld a,c	; 2A77
	ld b,c	; 2A78
loc_2A79:
	sub b	; 2A79
	pop hl	; 2A7A
	ret	; 2A7B
loc_2A7C:
	push af	; 2A7C
	push hl	; 2A7D
	push de	; 2A7E
	ld e,a	; 2A7F
	ld d,000h	; 2A80
	ld hl,0fcddh	; 2A82
	add hl,de	; 2A85
	ld a,b	; 2A86
	and 007h	; 2A87
	ld (hl),a	; 2A89
	pop de	; 2A8A
	pop hl	; 2A8B
	pop af	; 2A8C
	ret	; 2A8D
; Tempo_Set [C] YM2610 timer B
Tempo_Set:
	push ix	; 2A8E
	ld ix,0faceh	; 2A90
	ld e,a	; 2A94
	ld d,026h	; 2A95
	call Ym_WriteA	; 2A97
	ld (ix+6),a	; 2A9A
	pop ix	; 2A9D
	ret	; 2A9F
loc_2AA0:
	push ix	; 2AA0
	ld ix,0faceh	; 2AA2
	and 00fh	; 2AA6
	add a,a	; 2AA8
	ld e,a	; 2AA9
	ld d,000h	; 2AAA
	ld hl,dat_2BAE	; 2AAC
	add hl,de	; 2AAF
	ld e,(hl)	; 2AB0
	ld d,025h	; 2AB1
	call Ym_WriteA	; 2AB3
	ld (ix+5),e	; 2AB6
	inc hl	; 2AB9
	ld e,(hl)	; 2ABA
	ld d,024h	; 2ABB
	call Ym_WriteA	; 2ABD
	ld (ix+4),e	; 2AC0
	pop ix	; 2AC3
	ret	; 2AC5
; Ym_WriteA [C] register D = E, first port
Ym_WriteA:
	push af	; 2AC6
	ld a,d	; 2AC7
	out (004h),a	; 2AC8
	rst 008h	; 2ACA
	ld a,e	; 2ACB
	out (005h),a	; 2ACC
	rst 010h	; 2ACE
	pop af	; 2ACF
	ret	; 2AD0
; Ym_WriteB [C] register D = E, second port
Ym_WriteB:
	push af	; 2AD1
	ld a,d	; 2AD2
	out (006h),a	; 2AD3
	rst 008h	; 2AD5
	ld a,e	; 2AD6
	out (007h),a	; 2AD7
	rst 010h	; 2AD9
	pop af	; 2ADA
	ret	; 2ADB
loc_2ADC:
	push af	; 2ADC
	push bc	; 2ADD
	push de	; 2ADE
	push hl	; 2ADF
	push ix	; 2AE0
	cp 003h	; 2AE2
	jr nc,loc_2AF1	; 2AE4
	ld c,005h	; 2AE6
	ld hl,0fadeh	; 2AE8
	exx	; 2AEB
	ld c,004h	; 2AEC
	jp loc_2AFB	; 2AEE
loc_2AF1:
	ld c,007h	; 2AF1
	ld hl,0fb65h	; 2AF3
	exx	; 2AF6
	ld c,006h	; 2AF7
	sub 002h	; 2AF9
loc_2AFB:
	ld l,a	; 2AFB
	ld a,040h	; 2AFC
	add a,l	; 2AFE
	ld b,a	; 2AFF
	ex af,af'	; 2B00
	ld a,b	; 2B01
	ex af,af'	; 2B02
	ld a,l	; 2B03
	exx	; 2B04
	ld e,a	; 2B05
	ld d,000h	; 2B06
	add hl,de	; 2B08
	push hl	; 2B09
	pop ix	; 2B0A
	ld a,07fh	; 2B0C
	and b	; 2B0E
	ld b,a	; 2B0F
	ld e,080h	; 2B10
	ld d,000h	; 2B12
	add hl,de	; 2B14
	ld a,(hl)	; 2B15
	and 007h	; 2B16
	ld e,a	; 2B18
	ld d,000h	; 2B19
	ld hl,dat_2BA6	; 2B1B
	add hl,de	; 2B1E
	ld a,(hl)	; 2B1F
	bit 0,a	; 2B20
	call nz,loc_2B3B	; 2B22
	bit 1,a	; 2B25
	call nz,loc_2B44	; 2B27
	bit 2,a	; 2B2A
	call nz,loc_2B4D	; 2B2C
	bit 3,a	; 2B2F
	call nz,loc_2B56	; 2B31
	pop ix	; 2B34
	pop hl	; 2B36
	pop de	; 2B37
	pop bc	; 2B38
	pop af	; 2B39
	ret	; 2B3A
loc_2B3B:
	ld (ix+16),b	; 2B3B
	ld l,000h	; 2B3E
	call loc_2B5B	; 2B40
	ret	; 2B43
loc_2B44:
	ld (ix+24),b	; 2B44
	ld l,008h	; 2B47
	call loc_2B5B	; 2B49
	ret	; 2B4C
loc_2B4D:
	ld (ix+20),b	; 2B4D
	ld l,004h	; 2B50
	call loc_2B5B	; 2B52
	ret	; 2B55
loc_2B56:
	ld (ix+28),b	; 2B56
	ld l,00ch	; 2B59
loc_2B5B:
	ex af,af'	; 2B5B
	add a,l	; 2B5C
	exx	; 2B5D
	out (c),a	; 2B5E
	ld a,b	; 2B60
	ex af,af'	; 2B61
	rst 008h	; 2B62
	exx	; 2B63
	out (c),b	; 2B64
	rst 010h	; 2B66
	ret	; 2B67
loc_2B68:
	ex af,af'	; 2B68
	push de	; 2B69
	add a,003h	; 2B6A
	ld d,a	; 2B6C
	ld a,b	; 2B6D
	ld e,b	; 2B6E
	call Ym_WriteA	; 2B6F
	pop de	; 2B72
	ex af,af'	; 2B73
	ret	; 2B74
loc_2B75:
	push af	; 2B75
	push de	; 2B76
	push ix	; 2B77
	ld ix,0fc53h	; 2B79
	ld e,a	; 2B7D
	ld d,000h	; 2B7E
	add ix,de	; 2B80
	ld d,008h	; 2B82
	add a,d	; 2B84
	ld d,a	; 2B85
	ld e,b	; 2B86
	ld (ix+8),e	; 2B87
	call Ym_WriteB	; 2B8A
	pop ix	; 2B8D
	pop de	; 2B8F
	pop af	; 2B90
	ret	; 2B91
loc_2B92:
	push de	; 2B92
	push ix	; 2B93
	ld ix,0fc83h	; 2B95
	ld (ix+11),b	; 2B99
	ld d,01bh	; 2B9C
	ld e,b	; 2B9E
	call Ym_WriteA	; 2B9F
	pop ix	; 2BA2
	pop de	; 2BA4
	ret	; 2BA5
dat_2BA6:
	defb 008h,008h,008h,008h,00ah,00eh,00eh,00fh	; 2BA6
dat_2BAE:
	defb 0ebh,002h,0d5h,001h,0c0h,000h,051h,000h,032h,000h,028h,000h,01eh,000h	; 2BAE
; GateTable [C] ticks cut from the end of a note: 8 columns of the length / 4, 8 rows chosen by command $3D
GateTable:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,001h,001h,001h,001h,001h,001h	; 2BBC
	defb 001h,001h,001h,001h,002h,002h,002h,002h,001h,001h,002h,002h,002h,002h,003h,003h	; 2BCC
	defb 001h,001h,002h,002h,003h,003h,004h,004h,001h,001h,002h,003h,003h,004h,005h,005h	; 2BDC
	defb 001h,002h,002h,003h,004h,005h,005h,006h,001h,002h,003h,004h,004h,005h,006h,007h	; 2BEC
; ChannelBits [C] 1, 2, 4, 8, 16, 32
ChannelBits:
	defb 001h,002h,004h,008h,010h,020h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 2BFC
	defb 000h,000h,000h,000h	; 2C0C
; MusicBanks [C] 1 = the tune is in the second position of the ROM windows
MusicBanks:
	defb 000h,000h,000h,000h,000h,000h,001h,001h,001h,000h,001h,001h,001h,001h,001h,000h	; 2C10
	defb 000h,000h,000h,000h,000h,001h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 2C20
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,000h,000h,000h,000h,000h,000h,000h	; 2C30
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 2C40
; FmPatches [C] 101 FM instruments of 52 bytes; the tunes use 35 of them
FmPatches:
	defb 001h,004h,000h,000h,000h,000h,000h,000h,006h,001h,014h,000h,01ah,000h,000h,001h	; 2C50
	defb 003h,001h,019h,019h,019h,019h,002h,006h,002h,00ch,00ah,00ah,009h,00fh,001h,001h	; 2C60
	defb 000h,00ah,004h,005h,002h,005h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 2C70
	defb 000h,000h,000h,000h,000h,004h,003h,0fdh,0fdh,003h,003h,008h,004h,000h,015h,063h	; 2C80
	defb 040h,05ah,000h,000h,000h,000h,00fh,00fh,00fh,00fh,00ch,00ch,00ch,005h,006h,005h	; 2C90
	defb 006h,000h,000h,001h,009h,002h,007h,007h,007h,007h,000h,000h,000h,000h,000h,000h	; 2CA0
	defb 000h,000h,000h,000h,000h,000h,000h,000h,007h,005h,002h,0feh,0feh,002h,001h,000h	; 2CB0
	defb 000h,000h,019h,014h,00ah,000h,000h,002h,001h,001h,01ah,019h,019h,019h,010h,00ah	; 2CC0
	defb 004h,004h,009h,005h,008h,008h,006h,005h,00bh,00bh,00fh,00fh,00fh,00fh,000h,000h	; 2CD0
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,007h,005h,000h,000h	; 2CE0
	defb 000h,000h,001h,002h,000h,001h,017h,00dh,00ch,00ch,000h,000h,000h,000h,01fh,00eh	; 2CF0
	defb 00eh,00eh,007h,01fh,01fh,01fh,000h,000h,000h,000h,001h,000h,000h,000h,003h,006h	; 2D00
	defb 006h,006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 2D10
	defb 007h,001h,000h,0fdh,000h,000h,001h,001h,000h,000h,020h,022h,01ah,000h,000h,001h	; 2D20
	defb 001h,001h,01fh,01fh,01fh,01fh,010h,011h,009h,009h,007h,000h,000h,000h,00ch,00fh	; 2D30
	defb 00fh,00fh,00fh,00fh,00fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 2D40
	defb 000h,000h,000h,000h,005h,004h,0fdh,0fdh,003h,003h,004h,004h,004h,004h,016h,000h	; 2D50
	defb 017h,000h,000h,000h,000h,000h,01fh,012h,01fh,01fh,000h,000h,000h,000h,000h,001h	; 2D60
	defb 000h,001h,000h,003h,000h,003h,000h,006h,000h,006h,000h,000h,000h,000h,000h,000h	; 2D70
	defb 000h,000h,000h,000h,000h,000h,005h,000h,006h,000h,000h,000h,000h,000h,001h,000h	; 2D80
	defb 000h,001h,016h,018h,01eh,000h,002h,000h,000h,001h,01fh,01fh,01fh,01ch,00fh,010h	; 2D90
	defb 00dh,014h,008h,005h,008h,008h,006h,000h,000h,001h,00fh,00fh,007h,00ch,000h,000h	; 2DA0
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,000h,000h,0fdh	; 2DB0
	defb 003h,000h,00ah,000h,000h,000h,024h,02dh,013h,000h,000h,000h,001h,001h,01fh,01fh	; 2DC0
	defb 01fh,01fh,012h,00eh,00ah,00ah,000h,004h,004h,003h,002h,002h,002h,002h,006h,006h	; 2DD0
	defb 006h,006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 2DE0
	defb 005h,000h,000h,000h,000h,000h,000h,000h,000h,000h,014h,014h,014h,000h,000h,000h	; 2DF0
	defb 000h,000h,01fh,01fh,01fh,01fh,006h,01fh,01fh,01fh,000h,000h,000h,000h,00fh,000h	; 2E00
	defb 000h,000h,00fh,00fh,00fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 2E10
	defb 000h,000h,006h,000h,007h,000h,000h,000h,000h,000h,002h,000h,000h,001h,017h,014h	; 2E20
	defb 01ch,000h,001h,000h,000h,001h,01fh,01fh,01fh,01ch,004h,008h,008h,008h,000h,000h	; 2E30
	defb 000h,000h,00fh,000h,000h,000h,00fh,00fh,00fh,00fh,00eh,000h,000h,000h,000h,000h	; 2E40
	defb 000h,000h,000h,000h,000h,000h,000h,000h,005h,001h,003h,0fdh,0fdh,003h,009h,007h	; 2E50
	defb 001h,001h,031h,02eh,01ah,000h,000h,000h,000h,000h,013h,015h,00bh,00eh,012h,00eh	; 2E60
	defb 01fh,01fh,004h,006h,003h,001h,005h,006h,000h,000h,00fh,00fh,00fh,00fh,000h,000h	; 2E70
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,000h,007h,005h,003h,003h	; 2E80
	defb 0fdh,0fdh,001h,001h,001h,001h,014h,000h,014h,000h,000h,000h,000h,000h,01fh,01fh	; 2E90
	defb 01fh,01fh,007h,005h,007h,005h,001h,001h,001h,001h,002h,000h,002h,000h,00dh,00dh	; 2EA0
	defb 00eh,00dh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,007h,001h	; 2EB0
	defb 006h,002h,003h,001h,0fdh,0ffh,000h,005h,000h,001h,01ah,015h,029h,000h,001h,002h	; 2EC0
	defb 002h,003h,01fh,01fh,01fh,01fh,00fh,00dh,009h,003h,004h,002h,004h,004h,003h,009h	; 2ED0
	defb 00bh,00bh,005h,005h,005h,005h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 2EE0
	defb 000h,000h,000h,000h,007h,005h,0ffh,000h,003h,000h,001h,002h,000h,001h,020h,018h	; 2EF0
	defb 014h,000h,000h,000h,000h,000h,01eh,01fh,01ch,01fh,002h,004h,000h,002h,001h,001h	; 2F00
	defb 001h,001h,001h,001h,001h,001h,00dh,00dh,00dh,00dh,000h,000h,000h,000h,000h,000h	; 2F10
	defb 000h,000h,000h,000h,000h,000h,000h,000h,007h,002h,003h,0fdh,0fdh,000h,001h,002h	; 2F20
	defb 001h,001h,021h,024h,018h,000h,002h,002h,002h,002h,008h,01eh,01bh,019h,006h,00dh	; 2F30
	defb 00dh,012h,001h,00ch,002h,005h,001h,008h,001h,000h,00fh,00fh,00fh,00fh,000h,000h	; 2F40
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,007h,004h,003h,003h	; 2F50
	defb 0fdh,0fdh,002h,004h,002h,004h,01ch,000h,01ch,000h,000h,000h,000h,000h,01fh,01fh	; 2F60
	defb 01fh,01fh,006h,01fh,006h,01fh,008h,000h,008h,000h,006h,000h,006h,000h,00fh,00fh	; 2F70
	defb 00fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,007h,000h	; 2F80
	defb 007h,002h,001h,000h,000h,000h,001h,001h,001h,001h,01dh,026h,018h,000h,003h,000h	; 2F90
	defb 000h,000h,01fh,01fh,01fh,01ah,01fh,01fh,01fh,01fh,009h,008h,007h,000h,000h,000h	; 2FA0
	defb 000h,000h,004h,004h,004h,005h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 2FB0
	defb 000h,000h,000h,000h,007h,004h,003h,003h,0fdh,0fdh,002h,004h,002h,004h,01ch,000h	; 2FC0
	defb 01ch,000h,000h,000h,000h,000h,01fh,01fh,01fh,01fh,006h,01fh,006h,01fh,008h,000h	; 2FD0
	defb 008h,000h,006h,000h,006h,000h,00fh,00fh,00fh,00fh,000h,000h,000h,000h,000h,000h	; 2FE0
	defb 000h,000h,000h,000h,000h,000h,006h,000h,007h,003h,000h,000h,0ffh,000h,000h,002h	; 2FF0
	defb 002h,002h,02ah,00ah,00ah,000h,000h,000h,000h,000h,01bh,012h,012h,012h,00ah,01fh	; 3000
	defb 01fh,01fh,000h,000h,000h,000h,004h,000h,000h,000h,00ah,00ah,00ah,00ah,000h,000h	; 3010
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,000h,006h,000h,000h,000h	; 3020
	defb 000h,000h,000h,000h,000h,000h,012h,014h,013h,000h,000h,000h,000h,000h,01fh,01fh	; 3030
	defb 01fh,01fh,002h,01fh,01fh,01fh,000h,000h,000h,000h,00fh,000h,000h,000h,00fh,00fh	; 3040
	defb 00fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,000h	; 3050
	defb 006h,004h,003h,003h,0ffh,0ffh,002h,002h,003h,003h,01ch,000h,01ah,000h,000h,000h	; 3060
	defb 000h,000h,012h,016h,00eh,00fh,006h,00eh,006h,006h,001h,001h,001h,001h,003h,00fh	; 3070
	defb 003h,003h,007h,009h,007h,009h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 3080
	defb 000h,000h,000h,000h,006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,012h,014h	; 3090
	defb 013h,000h,000h,000h,000h,000h,01fh,01fh,01fh,01fh,002h,01fh,01fh,01fh,000h,000h	; 30A0
	defb 000h,000h,00fh,000h,000h,000h,00fh,00fh,00fh,00fh,000h,000h,000h,000h,000h,000h	; 30B0
	defb 000h,000h,000h,000h,000h,000h,006h,000h,006h,000h,000h,000h,000h,000h,000h,000h	; 30C0
	defb 000h,000h,012h,014h,013h,000h,000h,000h,000h,000h,01fh,01fh,01fh,01fh,002h,01fh	; 30D0
	defb 01fh,01fh,000h,000h,000h,000h,00fh,000h,000h,000h,00fh,00fh,00fh,00fh,000h,000h	; 30E0
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,000h,006h,000h,000h,000h	; 30F0
	defb 000h,000h,000h,000h,000h,000h,012h,014h,013h,000h,000h,000h,000h,000h,01fh,01fh	; 3100
	defb 01fh,01fh,002h,01fh,01fh,01fh,000h,000h,000h,000h,00fh,000h,000h,000h,00fh,00fh	; 3110
	defb 00fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,000h	; 3120
	defb 006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,012h,014h,013h,000h,000h,000h	; 3130
	defb 000h,000h,01fh,01fh,01fh,01fh,002h,01fh,01fh,01fh,000h,000h,000h,000h,00fh,000h	; 3140
	defb 000h,000h,00fh,00fh,00fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 3150
	defb 000h,000h,006h,000h,006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,012h,014h	; 3160
	defb 013h,000h,000h,000h,000h,000h,01fh,01fh,01fh,01fh,002h,01fh,01fh,01fh,000h,000h	; 3170
	defb 000h,000h,00fh,000h,000h,000h,00fh,00fh,00fh,00fh,000h,000h,000h,000h,000h,000h	; 3180
	defb 000h,000h,000h,000h,000h,000h,006h,000h,006h,000h,000h,000h,000h,000h,000h,000h	; 3190
	defb 000h,000h,012h,014h,013h,000h,000h,000h,000h,000h,01fh,01fh,01fh,01fh,002h,01fh	; 31A0
	defb 01fh,01fh,000h,000h,000h,000h,00fh,000h,000h,000h,00fh,00fh,00fh,00fh,000h,000h	; 31B0
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,000h,006h,000h,000h,000h	; 31C0
	defb 000h,000h,000h,000h,000h,000h,012h,014h,013h,000h,000h,000h,000h,000h,01fh,01fh	; 31D0
	defb 01fh,01fh,002h,01fh,01fh,01fh,000h,000h,000h,000h,00fh,000h,000h,000h,00fh,00fh	; 31E0
	defb 00fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,000h	; 31F0
	defb 006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,012h,014h,013h,000h,000h,000h	; 3200
	defb 000h,000h,01fh,01fh,01fh,01fh,002h,01fh,01fh,01fh,000h,000h,000h,000h,00fh,000h	; 3210
	defb 000h,000h,00fh,00fh,00fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 3220
	defb 000h,000h,006h,000h,006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,012h,014h	; 3230
	defb 013h,000h,000h,000h,000h,000h,01fh,01fh,01fh,01fh,002h,01fh,01fh,01fh,000h,000h	; 3240
	defb 000h,000h,00fh,000h,000h,000h,00fh,00fh,00fh,00fh,000h,000h,000h,000h,000h,000h	; 3250
	defb 000h,000h,000h,000h,000h,000h,006h,000h,006h,000h,000h,000h,000h,000h,000h,000h	; 3260
	defb 000h,000h,012h,014h,013h,000h,000h,000h,000h,000h,01fh,01fh,01fh,01fh,002h,01fh	; 3270
	defb 01fh,01fh,000h,000h,000h,000h,00fh,000h,000h,000h,00fh,00fh,00fh,00fh,000h,000h	; 3280
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,000h,006h,000h,000h,000h	; 3290
	defb 000h,000h,000h,000h,000h,000h,012h,014h,013h,000h,000h,000h,000h,000h,01fh,01fh	; 32A0
	defb 01fh,01fh,002h,01fh,01fh,01fh,000h,000h,000h,000h,00fh,000h,000h,000h,00fh,00fh	; 32B0
	defb 00fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,000h	; 32C0
	defb 001h,004h,0fdh,000h,000h,003h,002h,004h,002h,004h,000h,000h,005h,000h,001h,000h	; 32D0
	defb 001h,000h,019h,01fh,019h,01fh,01fh,00ah,01fh,00ah,001h,001h,001h,001h,001h,002h	; 32E0
	defb 001h,002h,003h,00ah,003h,00ah,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 32F0
	defb 000h,000h,000h,000h,002h,002h,003h,0fdh,001h,003h,000h,007h,000h,001h,018h,015h	; 3300
	defb 027h,000h,002h,002h,002h,002h,01fh,01fh,01fh,01eh,00ch,00dh,002h,001h,00ah,002h	; 3310
	defb 008h,008h,003h,009h,00bh,00bh,00dh,00fh,005h,006h,000h,000h,000h,000h,000h,000h	; 3320
	defb 000h,000h,000h,000h,000h,000h,000h,000h,004h,004h,0ffh,003h,003h,003h,001h,002h	; 3330
	defb 000h,001h,024h,008h,01dh,007h,000h,000h,000h,000h,019h,01ch,014h,01ch,012h,004h	; 3340
	defb 00fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,00fh,00fh,00fh,00fh,000h,000h	; 3350
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,016h,011h,000h,004h,001h,000h	; 3360
	defb 0fdh,000h,001h,001h,000h,000h,007h,009h,007h,009h,000h,000h,000h,000h,008h,01fh	; 3370
	defb 008h,01fh,000h,00fh,000h,00fh,00ah,000h,00ah,000h,000h,000h,000h,000h,00ah,00ah	; 3380
	defb 00ah,00ah,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 3390
	defb 005h,000h,000h,000h,000h,000h,000h,000h,000h,000h,014h,014h,014h,000h,000h,000h	; 33A0
	defb 000h,000h,01fh,01fh,01fh,01fh,006h,01fh,01fh,01fh,000h,000h,000h,000h,00fh,000h	; 33B0
	defb 000h,000h,00fh,00fh,00fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 33C0
	defb 000h,000h,006h,000h,005h,000h,000h,0fdh,003h,000h,003h,000h,001h,000h,01eh,019h	; 33D0
	defb 016h,000h,000h,000h,001h,001h,01fh,01fh,01fh,01fh,003h,003h,003h,002h,001h,002h	; 33E0
	defb 002h,003h,00ah,002h,002h,005h,000h,007h,000h,006h,000h,000h,000h,000h,000h,000h	; 33F0
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,004h,003h,0fdh,0fdh,003h,003h,008h	; 3400
	defb 004h,000h,015h,063h,040h,05ah,000h,000h,000h,000h,00fh,00fh,00fh,00fh,00ch,00ch	; 3410
	defb 00ch,005h,006h,005h,006h,000h,000h,001h,009h,002h,007h,007h,007h,007h,000h,000h	; 3420
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,004h,005h,003h,0fdh	; 3430
	defb 0fdh,003h,008h,008h,003h,000h,014h,000h,01eh,000h,000h,002h,000h,002h,01fh,01fh	; 3440
	defb 01fh,01fh,002h,005h,004h,005h,003h,003h,003h,003h,002h,002h,002h,002h,000h,007h	; 3450
	defb 000h,007h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 3460
	defb 007h,005h,000h,000h,000h,000h,001h,002h,000h,001h,017h,00dh,00ch,00ch,000h,000h	; 3470
	defb 000h,000h,01fh,00eh,00eh,00eh,007h,01fh,01fh,01fh,000h,000h,000h,000h,001h,000h	; 3480
	defb 000h,000h,003h,006h,006h,006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 3490
	defb 000h,000h,000h,000h,007h,005h,003h,0fdh,0fdh,003h,000h,001h,001h,001h,01bh,000h	; 34A0
	defb 000h,000h,003h,002h,003h,003h,010h,010h,010h,010h,003h,006h,007h,007h,000h,000h	; 34B0
	defb 000h,000h,00eh,00fh,00fh,00fh,005h,005h,007h,007h,000h,000h,000h,000h,000h,000h	; 34C0
	defb 000h,000h,000h,000h,000h,000h,000h,000h,006h,000h,000h,000h,000h,000h,000h,000h	; 34D0
	defb 000h,000h,012h,014h,013h,000h,000h,000h,000h,000h,01fh,01fh,01fh,01fh,002h,01fh	; 34E0
	defb 01fh,01fh,000h,000h,000h,000h,00fh,000h,000h,000h,00fh,00fh,00fh,00fh,000h,000h	; 34F0
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,000h,006h,000h,000h,000h	; 3500
	defb 000h,000h,000h,000h,000h,000h,012h,014h,013h,000h,000h,000h,000h,000h,01fh,01fh	; 3510
	defb 01fh,01fh,002h,01fh,01fh,01fh,000h,000h,000h,000h,00fh,000h,000h,000h,00fh,00fh	; 3520
	defb 00fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,000h	; 3530
	defb 006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,012h,014h,013h,000h,000h,000h	; 3540
	defb 000h,000h,01fh,01fh,01fh,01fh,002h,01fh,01fh,01fh,000h,000h,000h,000h,00fh,000h	; 3550
	defb 000h,000h,00fh,00fh,00fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 3560
	defb 000h,000h,006h,000h,006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,012h,014h	; 3570
	defb 013h,000h,000h,000h,000h,000h,01fh,01fh,01fh,01fh,002h,01fh,01fh,01fh,000h,000h	; 3580
	defb 000h,000h,00fh,000h,000h,000h,00fh,00fh,00fh,00fh,000h,000h,000h,000h,000h,000h	; 3590
	defb 000h,000h,000h,000h,000h,000h,006h,000h,006h,000h,000h,000h,000h,000h,000h,000h	; 35A0
	defb 000h,000h,012h,014h,013h,000h,000h,000h,000h,000h,01fh,01fh,01fh,01fh,002h,01fh	; 35B0
	defb 01fh,01fh,000h,000h,000h,000h,00fh,000h,000h,000h,00fh,00fh,00fh,00fh,000h,000h	; 35C0
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,000h,006h,000h,000h,000h	; 35D0
	defb 000h,000h,000h,000h,000h,000h,012h,014h,013h,000h,000h,000h,000h,000h,01fh,01fh	; 35E0
	defb 01fh,01fh,002h,01fh,01fh,01fh,000h,000h,000h,000h,00fh,000h,000h,000h,00fh,00fh	; 35F0
	defb 00fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,000h	; 3600
	defb 006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,012h,014h,013h,000h,000h,000h	; 3610
	defb 000h,000h,01fh,01fh,01fh,01fh,002h,01fh,01fh,01fh,000h,000h,000h,000h,00fh,000h	; 3620
	defb 000h,000h,00fh,00fh,00fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 3630
	defb 000h,000h,006h,000h,006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,012h,014h	; 3640
	defb 013h,000h,000h,000h,000h,000h,01fh,01fh,01fh,01fh,002h,01fh,01fh,01fh,000h,000h	; 3650
	defb 000h,000h,00fh,000h,000h,000h,00fh,00fh,00fh,00fh,000h,000h,000h,000h,000h,000h	; 3660
	defb 000h,000h,000h,000h,000h,000h,006h,000h,006h,000h,000h,000h,000h,000h,000h,000h	; 3670
	defb 000h,000h,012h,014h,013h,000h,000h,000h,000h,000h,01fh,01fh,01fh,01fh,002h,01fh	; 3680
	defb 01fh,01fh,000h,000h,000h,000h,00fh,000h,000h,000h,00fh,00fh,00fh,00fh,000h,000h	; 3690
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,000h,006h,000h,000h,000h	; 36A0
	defb 000h,000h,000h,000h,000h,000h,012h,014h,013h,000h,000h,000h,000h,000h,01fh,01fh	; 36B0
	defb 01fh,01fh,002h,01fh,01fh,01fh,000h,000h,000h,000h,00fh,000h,000h,000h,00fh,00fh	; 36C0
	defb 00fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,000h	; 36D0
	defb 006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,012h,014h,013h,000h,000h,000h	; 36E0
	defb 000h,000h,01fh,01fh,01fh,01fh,002h,01fh,01fh,01fh,000h,000h,000h,000h,00fh,000h	; 36F0
	defb 000h,000h,00fh,00fh,00fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 3700
	defb 000h,000h,006h,000h,006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,012h,014h	; 3710
	defb 013h,000h,000h,000h,000h,000h,01fh,01fh,01fh,01fh,002h,01fh,01fh,01fh,000h,000h	; 3720
	defb 000h,000h,00fh,000h,000h,000h,00fh,00fh,00fh,00fh,000h,000h,000h,000h,000h,000h	; 3730
	defb 000h,000h,000h,000h,000h,000h,006h,000h,006h,000h,000h,000h,000h,000h,000h,000h	; 3740
	defb 000h,000h,012h,014h,013h,000h,000h,000h,000h,000h,01fh,01fh,01fh,01fh,002h,01fh	; 3750
	defb 01fh,01fh,000h,000h,000h,000h,00fh,000h,000h,000h,00fh,00fh,00fh,00fh,000h,000h	; 3760
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,000h,006h,000h,000h,000h	; 3770
	defb 000h,000h,000h,000h,000h,000h,012h,014h,013h,000h,000h,000h,000h,000h,01fh,01fh	; 3780
	defb 01fh,01fh,002h,01fh,01fh,01fh,000h,000h,000h,000h,00fh,000h,000h,000h,00fh,00fh	; 3790
	defb 00fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,000h	; 37A0
	defb 006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,012h,014h,013h,000h,000h,000h	; 37B0
	defb 000h,000h,01fh,01fh,01fh,01fh,002h,01fh,01fh,01fh,000h,000h,000h,000h,00fh,000h	; 37C0
	defb 000h,000h,00fh,00fh,00fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 37D0
	defb 000h,000h,006h,000h,006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,012h,014h	; 37E0
	defb 013h,000h,000h,000h,000h,000h,01fh,01fh,01fh,01fh,002h,01fh,01fh,01fh,000h,000h	; 37F0
	defb 000h,000h,00fh,000h,000h,000h,00fh,00fh,00fh,00fh,000h,000h,000h,000h,000h,000h	; 3800
	defb 000h,000h,000h,000h,000h,000h,006h,000h,006h,000h,000h,000h,000h,000h,000h,000h	; 3810
	defb 000h,000h,012h,014h,013h,000h,000h,000h,000h,000h,01fh,01fh,01fh,01fh,002h,01fh	; 3820
	defb 01fh,01fh,000h,000h,000h,000h,00fh,000h,000h,000h,00fh,00fh,00fh,00fh,000h,000h	; 3830
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,000h,006h,000h,000h,000h	; 3840
	defb 000h,000h,000h,000h,000h,000h,012h,014h,013h,000h,000h,000h,000h,000h,01fh,01fh	; 3850
	defb 01fh,01fh,002h,01fh,01fh,01fh,000h,000h,000h,000h,00fh,000h,000h,000h,00fh,00fh	; 3860
	defb 00fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,000h	; 3870
	defb 006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,012h,014h,013h,000h,000h,000h	; 3880
	defb 000h,000h,01fh,01fh,01fh,01fh,002h,01fh,01fh,01fh,000h,000h,000h,000h,00fh,000h	; 3890
	defb 000h,000h,00fh,00fh,00fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 38A0
	defb 000h,000h,006h,000h,006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,012h,014h	; 38B0
	defb 013h,000h,000h,000h,000h,000h,01fh,01fh,01fh,01fh,002h,01fh,01fh,01fh,000h,000h	; 38C0
	defb 000h,000h,00fh,000h,000h,000h,00fh,00fh,00fh,00fh,000h,000h,000h,000h,000h,000h	; 38D0
	defb 000h,000h,000h,000h,000h,000h,006h,000h,006h,000h,000h,000h,000h,000h,000h,000h	; 38E0
	defb 000h,000h,012h,014h,013h,000h,000h,000h,000h,000h,01fh,01fh,01fh,01fh,002h,01fh	; 38F0
	defb 01fh,01fh,000h,000h,000h,000h,00fh,000h,000h,000h,00fh,00fh,00fh,00fh,000h,000h	; 3900
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,000h,006h,000h,000h,000h	; 3910
	defb 000h,000h,000h,000h,000h,000h,012h,014h,013h,000h,000h,000h,000h,000h,01fh,01fh	; 3920
	defb 01fh,01fh,002h,01fh,01fh,01fh,000h,000h,000h,000h,00fh,000h,000h,000h,00fh,00fh	; 3930
	defb 00fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,000h	; 3940
	defb 004h,000h,0fdh,003h,001h,000h,003h,003h,000h,000h,017h,028h,019h,000h,001h,003h	; 3950
	defb 003h,003h,01fh,01dh,01fh,01fh,012h,00ah,004h,003h,00fh,008h,008h,008h,00bh,005h	; 3960
	defb 00dh,00bh,000h,000h,000h,006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 3970
	defb 000h,000h,032h,002h,007h,002h,0ffh,002h,0feh,001h,002h,002h,005h,001h,01ah,012h	; 3980
	defb 02fh,00ah,001h,001h,000h,000h,012h,014h,014h,012h,014h,014h,007h,007h,000h,00fh	; 3990
	defb 005h,005h,001h,000h,000h,000h,007h,009h,007h,007h,000h,000h,000h,000h,000h,000h	; 39A0
	defb 000h,000h,000h,000h,000h,000h,000h,000h,007h,002h,000h,000h,000h,000h,001h,007h	; 39B0
	defb 001h,001h,019h,028h,028h,000h,000h,000h,000h,000h,00fh,00fh,00fh,014h,00ah,00ah	; 39C0
	defb 00ah,005h,002h,002h,002h,002h,005h,00ah,005h,001h,006h,006h,006h,008h,000h,000h	; 39D0
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,007h,005h,000h,000h	; 39E0
	defb 000h,000h,001h,001h,001h,000h,017h,00dh,00ch,00ch,000h,001h,000h,001h,010h,014h	; 39F0
	defb 014h,014h,004h,007h,007h,007h,004h,004h,004h,004h,001h,003h,003h,003h,003h,006h	; 3A00
	defb 006h,006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 3A10
	defb 007h,002h,000h,000h,000h,000h,002h,000h,000h,000h,013h,00ah,010h,000h,002h,000h	; 3A20
	defb 000h,001h,000h,001h,007h,012h,000h,000h,000h,003h,01fh,01fh,002h,000h,01fh,01fh	; 3A30
	defb 000h,002h,01fh,01fh,01fh,008h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 3A40
	defb 000h,000h,000h,000h,007h,005h,000h,000h,000h,000h,001h,002h,000h,001h,017h,00dh	; 3A50
	defb 00ch,00ch,000h,000h,000h,000h,01fh,00eh,00eh,00eh,007h,01fh,01fh,01fh,000h,000h	; 3A60
	defb 000h,000h,001h,000h,000h,000h,003h,006h,006h,006h,000h,000h,000h,000h,000h,000h	; 3A70
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,003h	; 3A80
	defb 002h,000h,022h,007h,027h,000h,003h,003h,000h,000h,019h,01fh,01fh,01fh,012h,011h	; 3A90
	defb 014h,00fh,00ah,000h,00ah,00dh,00fh,00fh,00fh,00fh,003h,006h,003h,008h,000h,000h	; 3AA0
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,007h,000h,003h,0fdh	; 3AB0
	defb 003h,0fdh,009h,007h,001h,003h,026h,026h,025h,000h,000h,000h,000h,000h,012h,012h	; 3AC0
	defb 00fh,00fh,000h,000h,005h,008h,000h,000h,000h,000h,000h,000h,001h,002h,003h,003h	; 3AD0
	defb 003h,009h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,030h,001h	; 3AE0
	defb 007h,005h,000h,000h,000h,000h,001h,002h,000h,001h,017h,00dh,00ch,00ch,000h,000h	; 3AF0
	defb 000h,000h,01fh,00eh,00eh,00eh,007h,01fh,01fh,01fh,000h,000h,000h,000h,001h,000h	; 3B00
	defb 000h,000h,003h,006h,006h,006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 3B10
	defb 000h,000h,000h,000h,006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,012h,014h	; 3B20
	defb 013h,000h,000h,000h,000h,000h,01fh,01fh,01fh,01fh,002h,01fh,01fh,01fh,000h,000h	; 3B30
	defb 000h,000h,00fh,000h,000h,000h,00fh,00fh,00fh,00fh,000h,000h,000h,000h,000h,000h	; 3B40
	defb 000h,000h,000h,000h,000h,000h,006h,000h,007h,005h,0fdh,0fdh,003h,003h,002h,001h	; 3B50
	defb 002h,001h,01dh,000h,01bh,000h,001h,000h,001h,000h,010h,010h,010h,010h,00ah,00ch	; 3B60
	defb 005h,000h,001h,00fh,003h,005h,000h,009h,009h,009h,007h,009h,007h,007h,000h,000h	; 3B70
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,014h,00fh,007h,002h,0ffh,000h	; 3B80
	defb 001h,000h,001h,001h,001h,001h,020h,02ah,02dh,000h,000h,000h,000h,000h,00fh,010h	; 3B90
	defb 00fh,010h,008h,00ah,000h,006h,001h,001h,001h,001h,001h,001h,001h,001h,002h,002h	; 3BA0
	defb 002h,008h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 3BB0
	defb 006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,012h,014h,013h,000h,000h,000h	; 3BC0
	defb 000h,000h,01fh,01fh,01fh,01fh,002h,01fh,01fh,01fh,000h,000h,000h,000h,00fh,000h	; 3BD0
	defb 000h,000h,00fh,00fh,00fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 3BE0
	defb 000h,000h,006h,000h,006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,012h,014h	; 3BF0
	defb 013h,000h,000h,000h,000h,000h,01fh,01fh,01fh,01fh,002h,01fh,01fh,01fh,000h,000h	; 3C00
	defb 000h,000h,00fh,000h,000h,000h,00fh,00fh,00fh,00fh,000h,000h,000h,000h,000h,000h	; 3C10
	defb 000h,000h,000h,000h,000h,000h,006h,000h,006h,000h,000h,000h,000h,000h,000h,000h	; 3C20
	defb 000h,000h,012h,014h,013h,000h,000h,000h,000h,000h,01fh,01fh,01fh,01fh,002h,01fh	; 3C30
	defb 01fh,01fh,000h,000h,000h,000h,00fh,000h,000h,000h,00fh,00fh,00fh,00fh,000h,000h	; 3C40
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,000h,006h,000h,000h,000h	; 3C50
	defb 000h,000h,000h,000h,000h,000h,012h,014h,013h,000h,000h,000h,000h,000h,01fh,01fh	; 3C60
	defb 01fh,01fh,002h,01fh,01fh,01fh,000h,000h,000h,000h,00fh,000h,000h,000h,00fh,00fh	; 3C70
	defb 00fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,000h	; 3C80
	defb 006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,012h,014h,013h,000h,000h,000h	; 3C90
	defb 000h,000h,01fh,01fh,01fh,01fh,002h,01fh,01fh,01fh,000h,000h,000h,000h,00fh,000h	; 3CA0
	defb 000h,000h,00fh,00fh,00fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 3CB0
	defb 000h,000h,006h,000h,006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,012h,014h	; 3CC0
	defb 013h,000h,000h,000h,000h,000h,01fh,01fh,01fh,01fh,002h,01fh,01fh,01fh,000h,000h	; 3CD0
	defb 000h,000h,00fh,000h,000h,000h,00fh,00fh,00fh,00fh,000h,000h,000h,000h,000h,000h	; 3CE0
	defb 000h,000h,000h,000h,000h,000h,006h,000h,006h,000h,000h,000h,000h,000h,000h,000h	; 3CF0
	defb 000h,000h,012h,014h,013h,000h,000h,000h,000h,000h,01fh,01fh,01fh,01fh,002h,01fh	; 3D00
	defb 01fh,01fh,000h,000h,000h,000h,00fh,000h,000h,000h,00fh,00fh,00fh,00fh,000h,000h	; 3D10
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,000h,006h,000h,000h,000h	; 3D20
	defb 000h,000h,000h,000h,000h,000h,012h,014h,013h,000h,000h,000h,000h,000h,01fh,01fh	; 3D30
	defb 01fh,01fh,002h,01fh,01fh,01fh,000h,000h,000h,000h,00fh,000h,000h,000h,00fh,00fh	; 3D40
	defb 00fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,000h	; 3D50
	defb 006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,012h,014h,013h,000h,000h,000h	; 3D60
	defb 000h,000h,01fh,01fh,01fh,01fh,002h,01fh,01fh,01fh,000h,000h,000h,000h,00fh,000h	; 3D70
	defb 000h,000h,00fh,00fh,00fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 3D80
	defb 000h,000h,006h,000h,006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,012h,014h	; 3D90
	defb 013h,000h,000h,000h,000h,000h,01fh,01fh,01fh,01fh,002h,01fh,01fh,01fh,000h,000h	; 3DA0
	defb 000h,000h,00fh,000h,000h,000h,00fh,00fh,00fh,00fh,000h,000h,000h,000h,000h,000h	; 3DB0
	defb 000h,000h,000h,000h,000h,000h,006h,000h,006h,000h,000h,000h,000h,000h,000h,000h	; 3DC0
	defb 000h,000h,012h,014h,013h,000h,000h,000h,000h,000h,01fh,01fh,01fh,01fh,002h,01fh	; 3DD0
	defb 01fh,01fh,000h,000h,000h,000h,00fh,000h,000h,000h,00fh,00fh,00fh,00fh,000h,000h	; 3DE0
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,000h,006h,000h,000h,000h	; 3DF0
	defb 000h,000h,000h,000h,000h,000h,012h,014h,013h,000h,000h,000h,000h,000h,01fh,01fh	; 3E00
	defb 01fh,01fh,002h,01fh,01fh,01fh,000h,000h,000h,000h,00fh,000h,000h,000h,00fh,00fh	; 3E10
	defb 00fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,000h	; 3E20
	defb 006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,012h,014h,013h,000h,000h,000h	; 3E30
	defb 000h,000h,01fh,01fh,01fh,01fh,002h,01fh,01fh,01fh,000h,000h,000h,000h,00fh,000h	; 3E40
	defb 000h,000h,00fh,00fh,00fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 3E50
	defb 000h,000h,006h,000h,006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,012h,014h	; 3E60
	defb 013h,000h,000h,000h,000h,000h,01fh,01fh,01fh,01fh,002h,01fh,01fh,01fh,000h,000h	; 3E70
	defb 000h,000h,00fh,000h,000h,000h,00fh,00fh,00fh,00fh,000h,000h,000h,000h,000h,000h	; 3E80
	defb 000h,000h,000h,000h,000h,000h,006h,000h,006h,000h,000h,000h,000h,000h,000h,000h	; 3E90
	defb 000h,000h,012h,014h,013h,000h,000h,000h,000h,000h,01fh,01fh,01fh,01fh,002h,01fh	; 3EA0
	defb 01fh,01fh,000h,000h,000h,000h,00fh,000h,000h,000h,00fh,00fh,00fh,00fh,000h,000h	; 3EB0
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,000h,006h,000h,000h,000h	; 3EC0
	defb 000h,000h,000h,000h,000h,000h,012h,014h,013h,000h,000h,000h,000h,000h,01fh,01fh	; 3ED0
	defb 01fh,01fh,002h,01fh,01fh,01fh,000h,000h,000h,000h,00fh,000h,000h,000h,00fh,00fh	; 3EE0
	defb 00fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,000h	; 3EF0
	defb 006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,012h,014h,013h,000h,000h,000h	; 3F00
	defb 000h,000h,01fh,01fh,01fh,01fh,002h,01fh,01fh,01fh,000h,000h,000h,000h,00fh,000h	; 3F10
	defb 000h,000h,00fh,00fh,00fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 3F20
	defb 000h,000h,006h,000h,006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,012h,014h	; 3F30
	defb 013h,000h,000h,000h,000h,000h,01fh,01fh,01fh,01fh,002h,01fh,01fh,01fh,000h,000h	; 3F40
	defb 000h,000h,00fh,000h,000h,000h,00fh,00fh,00fh,00fh,000h,000h,000h,000h,000h,000h	; 3F50
	defb 000h,000h,000h,000h,000h,000h,006h,000h,006h,000h,000h,000h,000h,000h,000h,000h	; 3F60
	defb 000h,000h,012h,014h,013h,000h,000h,000h,000h,000h,01fh,01fh,01fh,01fh,002h,01fh	; 3F70
	defb 01fh,01fh,000h,000h,000h,000h,00fh,000h,000h,000h,00fh,00fh,00fh,00fh,000h,000h	; 3F80
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,000h,006h,000h,000h,000h	; 3F90
	defb 000h,000h,000h,000h,000h,000h,012h,014h,013h,000h,000h,000h,000h,000h,01fh,01fh	; 3FA0
	defb 01fh,01fh,002h,01fh,01fh,01fh,000h,000h,000h,000h,00fh,000h,000h,000h,00fh,00fh	; 3FB0
	defb 00fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,000h	; 3FC0
	defb 007h,005h,000h,001h,0ffh,000h,001h,000h,001h,001h,01bh,000h,000h,01bh,002h,001h	; 3FD0
	defb 000h,001h,00eh,012h,014h,00ch,008h,008h,00eh,003h,000h,000h,000h,000h,009h,000h	; 3FE0
	defb 000h,000h,004h,008h,008h,00ah,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 3FF0
	defb 000h,000h,000h,000h,005h,002h,003h,001h,0fdh,0ffh,000h,007h,000h,001h,018h,015h	; 4000
	defb 027h,000h,001h,002h,002h,003h,01fh,01fh,01fh,01fh,00fh,00dh,009h,003h,00ah,002h	; 4010
	defb 008h,008h,003h,009h,00bh,00bh,00dh,00fh,008h,00ah,000h,000h,000h,000h,000h,000h	; 4020
	defb 000h,000h,000h,000h,000h,000h,000h,000h,007h,003h,0ffh,003h,003h,0ffh,002h,001h	; 4030
	defb 001h,001h,01ch,018h,01dh,000h,000h,000h,000h,000h,012h,014h,012h,014h,00eh,000h	; 4040
	defb 00eh,002h,000h,000h,000h,001h,004h,000h,005h,003h,00ah,00ah,00ah,00ah,000h,000h	; 4050
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,003h,004h,0fdh,0fdh	; 4060
	defb 003h,003h,001h,003h,000h,000h,000h,002h,001h,001h,002h,002h,002h,000h,014h,01ch	; 4070
	defb 01ah,017h,002h,001h,001h,003h,005h,008h,007h,005h,000h,00ah,000h,001h,009h,009h	; 4080
	defb 008h,00bh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,01eh,013h	; 4090
	defb 006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,012h,014h,013h,000h,000h,000h	; 40A0
	defb 000h,000h,01fh,01fh,01fh,01fh,006h,01fh,01fh,01fh,000h,000h,000h,000h,00fh,000h	; 40B0
	defb 000h,000h,00fh,00fh,00fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 40C0
	defb 000h,000h,006h,000h	; 40D0
; MusicTable [C] address of each tune, from code $20
MusicTable:
	defb 037h,06ah,0c1h,06ah,070h,074h,021h,07ch,0dah,07dh,003h,083h,000h,080h,011h,083h	; 40D4
	defb 023h,085h,000h,000h,08eh,0b4h,02fh,0b7h,081h,08ch,095h,08dh,035h,08fh,018h,085h	; 40E4
	defb 076h,086h,020h,08eh,0a0h,093h,093h,09ch,00ah,0a4h,03dh,090h,0ffh,095h,0ffh,0a6h	; 40F4
	defb 0f5h,0a8h,0d9h,0aah,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4104
	defb 09ah,0b3h,0d1h,0bbh,0b6h,0ddh,059h,0e0h,091h,0c8h,0cbh,0d3h,094h,0ach,029h,0e3h	; 4114
	defb 07eh,0b0h,0cch,0dbh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4124
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4134
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,00ah,0eeh	; 4144
; SsgEffectTable [C] address of each SSG effect, from code $60
SsgEffectTable:
	defb 094h,041h,0f4h,041h,0b1h,042h,0a4h,043h,03ah,044h,011h,046h,028h,047h,0d0h,047h	; 4154
	defb 08ah,048h,020h,049h,08ch,049h,0a0h,04ah,000h,000h,000h,000h,000h,000h,000h,000h	; 4164
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4174
dat_417F:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 417F
	defb 000h,000h,000h,000h,04bh,00ah,0a2h,041h,0bbh,041h,0d7h,041h,0f0h,041h,001h,001h	; 418F
	defb 001h,001h,000h,002h,089h,0c4h,001h,089h,0a1h,002h,089h,084h,001h,089h,0a4h,002h	; 419F
	defb 084h,0c4h,001h,084h,0ach,002h,084h,084h,001h,084h,0a4h,055h,002h,040h,000h,002h	; 41AF
	defb 089h,0cch,001h,089h,0a4h,002h,089h,08ch,001h,089h,0ach,002h,084h,0cch,001h,084h	; 41BF
	defb 0a4h,002h,084h,08ch,001h,084h,0ach,055h,002h,089h,0bch,001h,089h,094h,002h,089h	; 41CF
	defb 08ch,001h,089h,09ch,002h,084h,0bch,001h,084h,094h,002h,084h,08ch,001h,084h,09ch	; 41DF
	defb 055h,014h,040h,000h,042h,008h,002h,042h,039h,042h,073h,042h,0adh,042h,001h,001h	; 41EF
	defb 001h,001h,000h,002h,08ah,0a4h,002h,083h,0a4h,002h,08ah,0a2h,002h,083h,0a2h,002h	; 41FF
	defb 08ah,08bh,002h,083h,08bh,002h,08ah,0a4h,002h,083h,0a4h,002h,08ah,0a4h,002h,083h	; 420F
	defb 0a4h,002h,088h,0a4h,002h,083h,0a4h,002h,085h,0a4h,002h,082h,0a4h,002h,082h,0a4h	; 421F
	defb 002h,081h,0a4h,002h,081h,0a4h,002h,080h,0a4h,055h,002h,040h,000h,002h,08ah,0b6h	; 422F
	defb 002h,083h,0b6h,002h,08ah,0d5h,002h,083h,0d5h,002h,08ah,0deh,002h,083h,0deh,002h	; 423F
	defb 08ah,0b6h,002h,083h,0b6h,002h,08ah,0deh,002h,083h,0deh,002h,088h,0deh,002h,083h	; 424F
	defb 0deh,002h,085h,0deh,002h,082h,0deh,002h,082h,0deh,002h,081h,0deh,002h,081h,0deh	; 425F
	defb 002h,080h,0deh,055h,003h,040h,000h,002h,08ah,0a2h,002h,083h,0a2h,002h,08ah,08bh	; 426F
	defb 002h,083h,08bh,002h,08ah,084h,002h,083h,084h,002h,08ah,0a2h,002h,083h,0a2h,002h	; 427F
	defb 08ah,0abh,002h,083h,0abh,002h,088h,0abh,002h,083h,0abh,002h,085h,0abh,002h,082h	; 428F
	defb 0abh,002h,082h,0abh,002h,081h,0abh,002h,081h,0abh,002h,080h,0abh,055h,00ch,040h	; 429F
	defb 000h,042h,007h,0bfh,042h,008h,043h,054h,043h,0a0h,043h,001h,001h,001h,001h,000h	; 42AF
	defb 002h,08ch,08bh,001h,085h,08bh,002h,08ch,081h,001h,085h,081h,002h,08ch,082h,001h	; 42BF
	defb 085h,082h,002h,08ch,0afh,001h,085h,0afh,002h,08ch,08eh,001h,085h,08eh,002h,08ch	; 42CF
	defb 085h,001h,085h,085h,002h,08ch,08bh,001h,085h,08bh,002h,08ch,0aeh,001h,085h,0aeh	; 42DF
	defb 002h,088h,08eh,001h,083h,08eh,002h,088h,085h,001h,083h,085h,002h,088h,08bh,001h	; 42EF
	defb 083h,08bh,002h,088h,0aeh,001h,083h,0aeh,055h,002h,040h,000h,002h,08ch,09bh,001h	; 42FF
	defb 085h,09bh,002h,08ch,0b1h,001h,085h,0b1h,002h,08ch,0b2h,001h,085h,0b2h,002h,08ch	; 430F
	defb 0bfh,001h,085h,0bfh,002h,08ch,09eh,001h,085h,09eh,002h,08ch,095h,001h,085h,095h	; 431F
	defb 002h,08ch,09bh,001h,085h,09bh,002h,08ch,0beh,001h,085h,0beh,002h,088h,09eh,001h	; 432F
	defb 083h,09eh,002h,088h,095h,001h,083h,095h,002h,088h,09bh,001h,083h,09bh,002h,088h	; 433F
	defb 0beh,001h,083h,0beh,055h,001h,040h,000h,002h,08ch,0a4h,001h,085h,0a4h,002h,08ch	; 434F
	defb 085h,001h,085h,085h,002h,08ch,0a6h,001h,085h,0a6h,002h,08ch,0abh,001h,085h,0abh	; 435F
	defb 002h,08ch,0a4h,001h,085h,0a4h,002h,08ch,085h,001h,085h,085h,002h,08ch,0a6h,001h	; 436F
	defb 085h,0a6h,002h,08ch,0abh,001h,085h,0abh,002h,088h,0a4h,001h,083h,0a4h,002h,088h	; 437F
	defb 085h,001h,083h,085h,002h,088h,0a6h,001h,083h,0a6h,002h,088h,0abh,001h,083h,0abh	; 438F
	defb 055h,00ch,040h,000h,042h,006h,0b2h,043h,0ddh,043h,00bh,044h,036h,044h,001h,001h	; 439F
	defb 001h,001h,000h,002h,08ch,0cdh,001h,08ch,0c0h,002h,08ch,08ah,001h,08ch,0adh,002h	; 43AF
	defb 089h,0cdh,001h,089h,0c0h,002h,089h,08ah,001h,089h,0adh,002h,083h,0cdh,001h,083h	; 43BF
	defb 0c0h,002h,081h,0cdh,001h,081h,0c0h,002h,081h,0aah,001h,081h,0cdh,055h,002h,040h	; 43CF
	defb 000h,002h,08ch,0a0h,001h,08ch,0a0h,002h,08ch,08eh,001h,08ch,0aeh,002h,089h,0a0h	; 43DF
	defb 001h,089h,0cdh,002h,089h,08eh,001h,089h,0aeh,002h,083h,0c0h,001h,083h,0cdh,002h	; 43EF
	defb 081h,0c0h,001h,081h,0c0h,002h,081h,0aeh,001h,081h,0ceh,055h,002h,08ch,0beh,001h	; 43FF
	defb 08ch,09ah,002h,08ch,08eh,001h,08ch,09eh,002h,089h,0beh,001h,089h,09ah,002h,089h	; 440F
	defb 08eh,001h,089h,09eh,002h,083h,0beh,001h,083h,09ah,002h,081h,0beh,001h,081h,09ah	; 441F
	defb 002h,081h,08eh,001h,081h,09eh,055h,00ch,040h,000h,042h,008h,048h,044h,0dfh,044h	; 442F
	defb 076h,045h,00dh,046h,001h,001h,001h,001h,000h,002h,08ah,08eh,002h,006h,0aeh,002h	; 443F
	defb 08ah,08bh,002h,006h,0abh,002h,08ah,0aeh,002h,006h,0ceh,002h,08ah,0a5h,002h,006h	; 444F
	defb 0c5h,002h,08ah,0abh,002h,006h,0cbh,002h,087h,08eh,002h,002h,0aeh,002h,087h,08bh	; 445F
	defb 002h,002h,0abh,002h,087h,0aeh,002h,002h,0ceh,002h,087h,0a5h,002h,002h,0c5h,002h	; 446F
	defb 087h,0abh,002h,002h,0cbh,002h,083h,08eh,002h,001h,0aeh,002h,083h,08bh,002h,001h	; 447F
	defb 0abh,002h,083h,0aeh,002h,001h,0ceh,002h,083h,0a5h,002h,001h,0c5h,002h,083h,0abh	; 448F
	defb 002h,001h,0cbh,002h,081h,0aeh,002h,001h,0ceh,002h,081h,0abh,002h,001h,0cbh,002h	; 449F
	defb 081h,0ceh,002h,001h,0eeh,002h,081h,0c5h,002h,001h,0e5h,002h,081h,0cbh,002h,001h	; 44AF
	defb 0ebh,002h,080h,0aeh,002h,000h,0ceh,002h,080h,0abh,002h,000h,0cbh,002h,080h,0ceh	; 44BF
	defb 002h,000h,0eeh,002h,080h,0c5h,002h,000h,0e5h,002h,080h,0cbh,002h,000h,0ebh,055h	; 44CF
	defb 004h,040h,000h,002h,08ah,09eh,002h,08ah,09bh,002h,006h,09bh,002h,08ah,0beh,002h	; 44DF
	defb 006h,0beh,002h,08ah,0b5h,002h,006h,0b5h,002h,08ah,0bbh,002h,006h,0bbh,002h,087h	; 44EF
	defb 09eh,002h,002h,09eh,002h,087h,09bh,002h,002h,09bh,002h,087h,0beh,002h,002h,0beh	; 44FF
	defb 002h,087h,0b5h,002h,002h,0b5h,002h,087h,0bbh,002h,002h,0bbh,002h,083h,09eh,002h	; 450F
	defb 001h,0beh,002h,083h,09bh,002h,001h,0bbh,002h,083h,0beh,002h,001h,0deh,002h,083h	; 451F
	defb 0b5h,002h,001h,0d5h,002h,083h,0bbh,002h,001h,0dbh,002h,081h,0beh,002h,001h,0deh	; 452F
	defb 002h,081h,0bbh,002h,001h,0dbh,002h,081h,0beh,002h,001h,0beh,002h,081h,0b5h,002h	; 453F
	defb 001h,0b5h,002h,081h,0bbh,002h,001h,0bbh,002h,080h,0beh,002h,000h,0deh,002h,080h	; 454F
	defb 0bbh,002h,000h,0dbh,002h,080h,0deh,002h,000h,0deh,002h,080h,0d5h,002h,000h,0d5h	; 455F
	defb 002h,080h,0dbh,002h,000h,0dbh,055h,002h,08ah,06ah,002h,006h,08ah,002h,08ah,08dh	; 456F
	defb 002h,006h,0adh,002h,08ah,084h,002h,006h,0a4h,002h,08ah,08ah,002h,006h,0aah,002h	; 457F
	defb 08ah,0adh,002h,006h,0cdh,002h,087h,06ah,002h,002h,08ah,002h,087h,08dh,002h,002h	; 458F
	defb 0adh,002h,087h,084h,002h,002h,0a4h,002h,087h,08ah,002h,002h,0aah,002h,087h,0adh	; 459F
	defb 002h,002h,0cdh,002h,083h,06ah,002h,001h,08ah,002h,083h,08dh,002h,001h,0adh,002h	; 45AF
	defb 083h,084h,002h,001h,0a4h,002h,083h,08ah,002h,001h,0aah,002h,083h,0adh,002h,001h	; 45BF
	defb 0cdh,002h,081h,06ah,002h,001h,08ah,002h,081h,08dh,002h,001h,0adh,002h,081h,084h	; 45CF
	defb 002h,001h,0a4h,002h,081h,08ah,002h,001h,0aah,002h,081h,0adh,002h,001h,0cdh,002h	; 45DF
	defb 080h,06ah,002h,000h,08ah,002h,080h,08dh,002h,000h,0adh,002h,080h,084h,002h,000h	; 45EF
	defb 0a4h,002h,080h,08ah,002h,000h,0aah,002h,080h,0adh,002h,000h,0cdh,055h,00ch,040h	; 45FF
	defb 000h,042h,00ah,01fh,046h,074h,046h,0cch,046h,024h,047h,001h,001h,001h,001h,000h	; 460F
	defb 002h,08ch,0abh,002h,08ch,0a0h,002h,08ch,08bh,002h,08ch,0a0h,002h,087h,0abh,002h	; 461F
	defb 087h,0a0h,002h,087h,08bh,002h,087h,0a0h,002h,089h,0adh,002h,089h,0a6h,002h,089h	; 462F
	defb 08dh,002h,089h,0a6h,002h,085h,08dh,002h,085h,0a6h,002h,085h,08dh,002h,085h,0a6h	; 463F
	defb 002h,083h,0adh,002h,083h,0a6h,002h,083h,08dh,002h,083h,0a6h,002h,082h,0adh,002h	; 464F
	defb 082h,0a6h,002h,082h,08dh,002h,082h,0a6h,002h,081h,0adh,002h,081h,0a6h,002h,081h	; 465F
	defb 08dh,002h,081h,0a6h,055h,002h,040h,000h,002h,08ch,0afh,002h,08ch,0abh,002h,08ch	; 466F
	defb 08fh,002h,08ch,0abh,002h,087h,0afh,002h,087h,0abh,002h,087h,08fh,002h,087h,0abh	; 467F
	defb 002h,089h,0a5h,002h,089h,0cdh,002h,089h,085h,002h,089h,0cdh,002h,085h,0a5h,002h	; 468F
	defb 085h,0cdh,002h,085h,085h,002h,085h,0cdh,002h,083h,0a5h,002h,083h,0cdh,002h,083h	; 469F
	defb 085h,002h,083h,0cdh,002h,082h,0a5h,002h,082h,0cdh,002h,082h,085h,002h,082h,0cdh	; 46AF
	defb 002h,081h,0a5h,002h,081h,0cdh,002h,081h,085h,002h,081h,0cdh,055h,002h,040h,000h	; 46BF
	defb 002h,08ch,08fh,002h,08ch,090h,002h,08ch,08fh,002h,08ch,090h,002h,087h,0bfh,002h	; 46CF
	defb 087h,090h,002h,087h,08fh,002h,087h,090h,002h,089h,0b5h,002h,089h,096h,002h,089h	; 46DF
	defb 085h,002h,089h,096h,002h,085h,0b5h,002h,085h,096h,002h,085h,085h,002h,085h,096h	; 46EF
	defb 002h,083h,0b5h,002h,083h,096h,002h,083h,085h,002h,083h,096h,002h,082h,0b5h,002h	; 46FF
	defb 082h,096h,002h,082h,085h,002h,082h,096h,002h,081h,0b5h,002h,081h,096h,002h,081h	; 470F
	defb 085h,002h,081h,096h,055h,00ch,040h,000h,042h,008h,036h,047h,067h,047h,09bh,047h	; 471F
	defb 0cch,047h,001h,001h,001h,001h,000h,003h,08ah,084h,003h,08ah,086h,003h,08ah,0a1h	; 472F
	defb 003h,08ah,0a4h,003h,085h,084h,003h,085h,086h,003h,085h,0a1h,003h,085h,0a4h,003h	; 473F
	defb 082h,084h,003h,082h,086h,003h,082h,0a1h,003h,082h,0a4h,003h,081h,084h,003h,081h	; 474F
	defb 086h,003h,081h,0a1h,003h,081h,0a4h,055h,003h,040h,000h,003h,088h,094h,003h,088h	; 475F
	defb 096h,003h,088h,0b1h,003h,088h,0b4h,003h,083h,094h,003h,083h,096h,003h,083h,0b1h	; 476F
	defb 003h,083h,0b4h,003h,082h,094h,003h,082h,096h,003h,082h,0b1h,003h,082h,0b4h,003h	; 477F
	defb 081h,094h,003h,081h,096h,003h,081h,0b1h,003h,081h,0b4h,055h,003h,089h,086h,003h	; 478F
	defb 089h,0a1h,003h,089h,0a4h,003h,089h,0a6h,003h,084h,086h,003h,084h,0a1h,003h,084h	; 479F
	defb 0a4h,003h,084h,0a6h,003h,082h,086h,003h,082h,0a1h,003h,082h,0a4h,003h,082h,0a6h	; 47AF
	defb 003h,081h,086h,003h,081h,0a1h,003h,081h,0a4h,003h,081h,0a6h,055h,00ch,040h,000h	; 47BF
	defb 042h,008h,0deh,047h,015h,048h,04fh,048h,086h,048h,001h,001h,001h,001h,000h,002h	; 47CF
	defb 08ch,0a1h,002h,086h,0a1h,002h,08ch,0a4h,002h,086h,0a4h,002h,08ch,0c1h,002h,086h	; 47DF
	defb 0c1h,002h,087h,0a1h,001h,084h,0a1h,002h,087h,0a4h,001h,084h,0a4h,002h,087h,0c1h	; 47EF
	defb 001h,084h,0c1h,002h,083h,0a1h,001h,081h,0a1h,002h,083h,0a4h,001h,081h,0a4h,002h	; 47FF
	defb 083h,0c1h,001h,081h,0c1h,055h,002h,040h,000h,002h,08ch,0a5h,002h,086h,0a5h,002h	; 480F
	defb 08ch,0c1h,002h,086h,0c1h,002h,08ch,0c5h,002h,086h,0c5h,002h,087h,0a5h,001h,084h	; 481F
	defb 0a5h,002h,087h,0c1h,001h,084h,0c1h,002h,087h,0c5h,001h,084h,0c5h,002h,083h,0a5h	; 482F
	defb 001h,081h,0a5h,002h,083h,0c1h,001h,081h,0c1h,002h,083h,0c5h,001h,081h,0c5h,055h	; 483F
	defb 002h,08bh,095h,002h,086h,095h,002h,08bh,091h,002h,086h,091h,002h,08bh,0b5h,002h	; 484F
	defb 086h,0b5h,002h,086h,095h,001h,083h,095h,002h,086h,091h,001h,083h,091h,002h,086h	; 485F
	defb 0b5h,001h,083h,0b5h,002h,083h,095h,001h,081h,095h,002h,083h,091h,001h,081h,091h	; 486F
	defb 002h,083h,0b5h,001h,081h,0b5h,055h,00ch,040h,000h,042h,003h,098h,048h,0bdh,048h	; 487F
	defb 0dfh,048h,001h,049h,001h,001h,001h,001h,007h,053h,00eh,000h,001h,051h,038h,030h	; 488F
	defb 085h,02ch,030h,005h,02ch,030h,005h,02ch,006h,005h,02ch,006h,005h,02ch,006h,004h	; 489F
	defb 02ch,006h,003h,02ch,006h,002h,02ch,006h,001h,02ch,006h,000h,02ch,055h,002h,080h	; 48AF
	defb 00ch,030h,085h,0cch,030h,005h,0cch,030h,005h,0cch,006h,005h,0cch,006h,005h,0cch	; 48BF
	defb 006h,004h,0cch,006h,003h,0cch,006h,002h,0cch,006h,001h,0cch,006h,000h,0cch,055h	; 48CF
	defb 004h,080h,00ch,030h,085h,0ech,030h,005h,0ech,030h,005h,0ech,006h,005h,0ech,006h	; 48DF
	defb 005h,0ech,006h,004h,0ech,006h,003h,0ech,006h,002h,0ech,006h,001h,0ech,006h,000h	; 48EF
	defb 0ech,055h,030h,085h,028h,030h,005h,028h,030h,005h,028h,006h,005h,028h,006h,005h	; 48FF
	defb 028h,006h,004h,028h,006h,003h,028h,006h,002h,028h,006h,001h,028h,006h,000h,028h	; 490F
	defb 055h,008h,02eh,049h,04ah,049h,069h,049h,088h,049h,001h,001h,001h,001h,000h,006h	; 491F
	defb 08ch,0a0h,006h,008h,0a0h,006h,006h,0a0h,006h,088h,0a0h,006h,006h,0a0h,006h,004h	; 492F
	defb 0a0h,003h,084h,0a0h,003h,004h,0a0h,003h,002h,0a0h,055h,001h,080h,0b0h,006h,08ch	; 493F
	defb 0b0h,006h,008h,0b0h,006h,006h,0b0h,006h,088h,0b0h,006h,006h,0b0h,006h,004h,0b0h	; 494F
	defb 003h,084h,0b0h,003h,004h,0b0h,003h,002h,0b0h,055h,002h,080h,0b4h,006h,08ch,0b4h	; 495F
	defb 006h,008h,0b4h,006h,006h,0b4h,006h,088h,0b4h,006h,006h,0b4h,006h,004h,0b4h,003h	; 496F
	defb 084h,0b4h,003h,004h,0b4h,003h,002h,0b4h,055h,00ch,040h,000h,042h,007h,09ah,049h	; 497F
	defb 0efh,049h,047h,04ah,09ch,04ah,001h,001h,001h,001h,000h,002h,08ah,0cah,002h,08ah	; 498F
	defb 0aeh,002h,08ah,08ah,002h,08ah,0aah,002h,088h,0cah,002h,088h,0aeh,002h,088h,08ah	; 499F
	defb 002h,088h,0aah,002h,086h,0cah,001h,086h,0aeh,002h,086h,08ah,001h,086h,0aah,002h	; 49AF
	defb 084h,0cah,002h,084h,0aeh,002h,084h,08ah,002h,084h,0aah,002h,083h,0cah,002h,083h	; 49BF
	defb 0aeh,002h,083h,08ah,002h,083h,0aah,002h,082h,0cah,001h,082h,0aeh,002h,082h,08ah	; 49CF
	defb 001h,082h,0aah,002h,081h,0cah,002h,081h,0aeh,002h,081h,08ah,002h,081h,0aah,055h	; 49DF
	defb 002h,040h,000h,002h,08ah,0ceh,002h,08ah,0aah,002h,08ah,08eh,002h,08ah,0aeh,002h	; 49EF
	defb 088h,0ceh,002h,088h,0aah,002h,088h,08eh,002h,088h,0aeh,002h,086h,0ceh,001h,086h	; 49FF
	defb 0aah,002h,086h,08eh,001h,086h,0aeh,002h,084h,0ceh,002h,084h,0aah,002h,084h,08eh	; 4A0F
	defb 002h,084h,0aeh,002h,083h,0ceh,002h,083h,0aah,002h,083h,08eh,002h,083h,0aeh,002h	; 4A1F
	defb 082h,0ceh,001h,082h,0aah,002h,082h,08eh,001h,082h,0aeh,002h,081h,0ceh,002h,081h	; 4A2F
	defb 0aah,002h,081h,08eh,002h,081h,0aeh,055h,002h,08ah,0beh,002h,08ah,09ah,002h,08ah	; 4A3F
	defb 08eh,002h,08ah,09eh,002h,088h,0beh,002h,088h,09ah,002h,088h,08eh,002h,088h,09eh	; 4A4F
	defb 002h,086h,0beh,001h,086h,09ah,002h,086h,08eh,001h,086h,09eh,002h,084h,0beh,002h	; 4A5F
	defb 084h,09ah,002h,084h,08eh,002h,084h,09eh,002h,083h,0beh,002h,083h,09ah,002h,083h	; 4A6F
	defb 08eh,002h,083h,09eh,002h,082h,0beh,001h,082h,09ah,002h,082h,08eh,001h,082h,09eh	; 4A7F
	defb 002h,081h,0beh,002h,081h,09ah,002h,081h,08eh,002h,081h,09eh,055h,00ch,040h,000h	; 4A8F
	defb 042h,005h,0aeh,04ah,0c7h,04ah,0e3h,04ah,0fch,04ah,001h,001h,001h,001h,000h,001h	; 4A9F
	defb 08bh,04ah,001h,040h,000h,001h,08bh,04ah,001h,040h,000h,001h,08bh,04ah,001h,040h	; 4AAF
	defb 000h,001h,08bh,04ah,001h,040h,000h,055h,002h,080h,05ah,001h,08bh,05ah,001h,040h	; 4ABF
	defb 000h,001h,08bh,05ah,001h,040h,000h,001h,08bh,05ah,001h,040h,000h,001h,08bh,05ah	; 4ACF
	defb 001h,040h,000h,055h,001h,08bh,045h,001h,040h,000h,001h,08bh,045h,001h,040h,000h	; 4ADF
	defb 001h,08bh,045h,001h,040h,000h,001h,08bh,045h,001h,040h,000h,055h,006h,040h,000h	; 4AEF
	defb 042h,000h,00eh,04bh,03fh,04bh,06dh,04bh,09bh,04bh,001h,001h,001h,001h,000h,053h	; 4AFF
	defb 00eh,000h,001h,051h,000h,004h,08ah,08dh,004h,006h,08dh,004h,08ah,0ach,004h,006h	; 4B0F
	defb 0ach,004h,08ah,0abh,004h,006h,0abh,004h,088h,0abh,004h,004h,0abh,004h,086h,0abh	; 4B1F
	defb 004h,003h,0abh,004h,084h,0abh,004h,002h,0abh,004h,082h,0abh,004h,001h,0abh,055h	; 4B2F
	defb 002h,040h,000h,004h,08ah,08fh,004h,006h,08fh,004h,08ah,0aeh,004h,006h,0aeh,004h	; 4B3F
	defb 08ah,0cdh,004h,006h,0cdh,004h,088h,0cdh,004h,004h,0cdh,004h,086h,0cdh,004h,003h	; 4B4F
	defb 0cdh,004h,084h,0cdh,004h,002h,0cdh,004h,082h,0cdh,004h,001h,0cdh,055h,004h,040h	; 4B5F
	defb 000h,004h,08ah,08ah,004h,004h,08ah,004h,08ah,0a0h,004h,006h,0a0h,004h,08ah,0c4h	; 4B6F
	defb 004h,004h,0c4h,004h,088h,0c4h,004h,004h,0c4h,004h,086h,0c4h,004h,003h,0c4h,004h	; 4B7F
	defb 084h,0c4h,004h,002h,0c4h,004h,082h,0c4h,004h,001h,0c4h,055h,030h,040h,000h,00ah	; 4B8F
	defb 040h,000h,042h,008h,0a6h,04bh,001h,080h,09ch,044h,003h,01ch,088h,004h,01ah,086h	; 4B9F
	defb 004h,018h,084h,004h,012h,084h,004h,010h,084h,004h,00ch,082h,004h,030h,080h,005h	; 4BAF
	defb 030h,000h,005h,001h,040h,000h,05ah,000h,00ch,0cbh,04bh,001h,080h,09fh,044h,003h	; 4BBF
	defb 002h,098h,00bh,002h,017h,00bh,002h,016h,00bh,002h,015h,00bh,002h,014h,00bh,002h	; 4BCF
	defb 013h,00bh,002h,012h,00bh,002h,011h,00bh,002h,010h,00bh,002h,00fh,00bh,002h,00eh	; 4BDF
	defb 00bh,002h,00dh,00bh,002h,00ch,00bh,002h,00bh,00bh,002h,00ah,00bh,002h,009h,00bh	; 4BEF
	defb 002h,008h,00bh,002h,007h,00bh,002h,006h,00bh,002h,005h,00bh,002h,004h,00bh,002h	; 4BFF
	defb 004h,00bh,002h,004h,00bh,002h,004h,00bh,002h,005h,00bh,002h,006h,00bh,002h,007h	; 4C0F
	defb 00bh,002h,008h,00bh,002h,009h,00bh,002h,00ah,00bh,002h,00bh,00bh,002h,00ch,00bh	; 4C1F
	defb 002h,00dh,00bh,002h,00eh,00bh,002h,00fh,00bh,002h,010h,00bh,002h,011h,00bh,002h	; 4C2F
	defb 012h,00bh,002h,013h,00bh,002h,014h,00bh,001h,040h,000h,05ah,000h,00ch,050h,04ch	; 4C3F
	defb 001h,080h,09eh,044h,002h,002h,097h,008h,002h,016h,008h,002h,015h,008h,002h,014h	; 4C4F
	defb 008h,002h,013h,008h,002h,012h,008h,002h,011h,008h,002h,010h,008h,002h,00fh,008h	; 4C5F
	defb 002h,00eh,008h,002h,00dh,008h,002h,00ch,008h,002h,00bh,008h,002h,00ah,008h,002h	; 4C6F
	defb 009h,008h,002h,008h,008h,044h,003h,002h,007h,008h,002h,006h,008h,002h,005h,008h	; 4C7F
	defb 002h,004h,008h,002h,005h,008h,002h,006h,008h,002h,007h,008h,002h,008h,008h,002h	; 4C8F
	defb 009h,008h,002h,00ah,008h,002h,00bh,008h,002h,00ch,008h,002h,00dh,008h,002h,00eh	; 4C9F
	defb 008h,002h,00fh,008h,002h,010h,008h,002h,011h,008h,002h,012h,008h,002h,013h,008h	; 4CAF
	defb 002h,014h,008h,002h,015h,008h,002h,016h,008h,002h,017h,008h,002h,018h,008h,002h	; 4CBF
	defb 019h,008h,002h,01ah,008h,002h,01bh,008h,002h,01ch,008h,002h,01dh,008h,002h,01eh	; 4CCF
	defb 008h,002h,01fh,008h,001h,040h,000h,05ah,000h,010h,0ech,04ch,001h,080h,09ch,044h	; 4CDF
	defb 003h,006h,082h,03bh,001h,005h,03bh,001h,006h,03bh,001h,007h,03bh,001h,008h,03bh	; 4CEF
	defb 001h,009h,03bh,001h,00ah,03bh,001h,00bh,03bh,001h,00ch,03bh,001h,00dh,03bh,001h	; 4CFF
	defb 00eh,03bh,001h,00fh,03bh,001h,010h,03bh,001h,011h,03bh,001h,012h,03bh,001h,013h	; 4D0F
	defb 03bh,001h,014h,03bh,001h,015h,03bh,001h,016h,03bh,001h,017h,03bh,001h,018h,03bh	; 4D1F
	defb 001h,040h,000h,05ah,000h,00ch,038h,04dh,001h,080h,09eh,044h,002h,002h,094h,00dh	; 4D2F
	defb 002h,013h,00dh,002h,012h,00dh,002h,011h,00dh,002h,011h,00dh,002h,010h,00dh,002h	; 4D3F
	defb 00fh,00dh,002h,00eh,00dh,002h,00dh,00dh,002h,00ch,00dh,002h,00bh,00dh,002h,00ah	; 4D4F
	defb 00dh,044h,003h,002h,009h,00dh,002h,008h,00dh,002h,007h,00dh,002h,006h,00dh,002h	; 4D5F
	defb 005h,00dh,002h,004h,00dh,002h,004h,00dh,002h,004h,00dh,002h,004h,00dh,002h,006h	; 4D6F
	defb 00dh,002h,007h,00dh,002h,008h,00dh,002h,009h,00dh,002h,00ah,00dh,002h,00bh,00dh	; 4D7F
	defb 002h,00ch,00dh,002h,00dh,00dh,002h,00eh,00dh,002h,00fh,00dh,002h,010h,00dh,002h	; 4D8F
	defb 011h,00dh,002h,012h,00dh,002h,013h,00dh,002h,014h,00dh,002h,015h,00dh,002h,016h	; 4D9F
	defb 00dh,002h,017h,00dh,002h,018h,00dh,002h,019h,00dh,002h,01ah,00dh,002h,01bh,00dh	; 4DAF
	defb 002h,01ch,00dh,002h,01dh,00dh,002h,01eh,00dh,002h,01fh,00dh,001h,040h,000h,05ah	; 4DBF
	defb 000h,007h,0d4h,04dh,001h,080h,09fh,044h,003h,002h,09fh,006h,002h,00eh,006h,002h	; 4DCF
	defb 00dh,006h,002h,00ch,006h,002h,00bh,006h,002h,00ah,006h,002h,009h,006h,002h,008h	; 4DDF
	defb 006h,002h,007h,006h,002h,006h,006h,002h,005h,006h,002h,002h,006h,030h,000h,006h	; 4DEF
	defb 030h,000h,006h,030h,000h,006h,030h,000h,006h,030h,000h,006h,030h,000h,006h,030h	; 4DFF
	defb 000h,006h,030h,000h,006h,030h,000h,006h,030h,000h,006h,030h,000h,006h,030h,000h	; 4E0F
	defb 006h,030h,000h,006h,030h,000h,006h,030h,000h,006h,030h,000h,006h,030h,000h,006h	; 4E1F
	defb 030h,000h,006h,030h,000h,006h,030h,000h,006h,030h,000h,006h,030h,000h,006h,030h	; 4E2F
	defb 000h,006h,030h,000h,006h,030h,000h,006h,030h,000h,006h,030h,000h,006h,030h,000h	; 4E3F
	defb 006h,002h,005h,006h,002h,006h,006h,002h,007h,006h,002h,008h,006h,002h,009h,006h	; 4E4F
	defb 002h,00ah,006h,002h,00bh,006h,002h,00ch,006h,002h,00dh,006h,002h,00eh,006h,002h	; 4E5F
	defb 00fh,006h,002h,010h,006h,002h,011h,006h,002h,012h,006h,002h,013h,006h,002h,014h	; 4E6F
	defb 006h,002h,015h,006h,002h,016h,006h,002h,017h,006h,002h,018h,006h,002h,019h,006h	; 4E7F
	defb 002h,01ah,006h,002h,01bh,006h,002h,01ch,006h,002h,01dh,006h,002h,01eh,006h,002h	; 4E8F
	defb 01fh,006h,001h,040h,000h,05ah,000h,00ah,0aah,04eh,001h,080h,09fh,030h,082h,006h	; 4E9F
	defb 00ch,002h,006h,002h,005h,006h,002h,006h,006h,002h,007h,006h,002h,008h,006h,002h	; 4EAF
	defb 009h,006h,002h,00ah,006h,002h,00bh,006h,002h,00ch,006h,002h,00dh,006h,002h,00eh	; 4EBF
	defb 006h,002h,00fh,006h,002h,010h,006h,002h,011h,006h,002h,012h,006h,002h,013h,006h	; 4ECF
	defb 002h,014h,006h,001h,040h,000h,05ah,000h,008h,0ebh,04eh,001h,080h,099h,002h,093h	; 4EDF
	defb 00bh,002h,012h,00bh,002h,011h,00bh,002h,010h,00bh,002h,00fh,00bh,002h,00eh,00bh	; 4EEF
	defb 002h,00dh,00bh,002h,00ch,00bh,002h,00bh,00bh,002h,00ah,00bh,002h,009h,00bh,002h	; 4EFF
	defb 008h,00bh,002h,007h,00bh,002h,006h,00bh,002h,005h,00bh,002h,004h,00bh,030h,004h	; 4F0F
	defb 00bh,030h,004h,00bh,030h,004h,00bh,030h,004h,00bh,030h,004h,00bh,030h,004h,00bh	; 4F1F
	defb 030h,004h,00bh,030h,004h,00bh,030h,004h,00bh,030h,004h,00bh,030h,004h,00bh,030h	; 4F2F
	defb 004h,00bh,002h,005h,00bh,002h,006h,00bh,002h,007h,00bh,002h,008h,00bh,002h,009h	; 4F3F
	defb 00bh,002h,00ah,00bh,002h,00bh,00bh,002h,00ch,00bh,002h,00dh,00bh,002h,00eh,00bh	; 4F4F
	defb 002h,00fh,00bh,002h,010h,00bh,002h,011h,00bh,002h,012h,00bh,002h,013h,00bh,002h	; 4F5F
	defb 014h,00bh,002h,015h,00bh,002h,016h,00bh,002h,017h,00bh,002h,018h,00bh,002h,019h	; 4F6F
	defb 00bh,002h,01ah,00bh,002h,01bh,00bh,002h,01ch,00bh,002h,01dh,00bh,002h,01eh,00bh	; 4F7F
	defb 002h,01fh,00bh,001h,040h,000h,05ah,000h,00ah,09bh,04fh,001h,080h,09fh,044h,003h	; 4F8F
	defb 030h,084h,00ch,030h,004h,00ch,002h,005h,00ch,002h,006h,00ch,002h,007h,00ch,002h	; 4F9F
	defb 008h,00ch,002h,009h,00ch,002h,00ah,00ch,002h,00bh,00ch,002h,00ch,00ch,002h,00dh	; 4FAF
	defb 00ch,002h,00eh,00ch,002h,00fh,00ch,002h,010h,00ch,002h,011h,00ch,002h,012h,00ch	; 4FBF
	defb 002h,013h,00ch,002h,014h,00ch,002h,015h,00ch,002h,016h,00ch,002h,017h,00ch,002h	; 4FCF
	defb 018h,00ch,002h,019h,00ch,002h,01ah,00ch,002h,01bh,00ch,002h,01ch,00ch,002h,01dh	; 4FDF
	defb 00ch,002h,01eh,00ch,002h,01fh,00ch,001h,040h,000h,05ah,000h,00ch,0ffh,04fh,001h	; 4FEF
	defb 080h,09fh,044h,003h,024h,080h,006h,002h,002h,006h,002h,004h,006h,002h,006h,006h	; 4FFF
	defb 002h,008h,006h,002h,009h,006h,002h,00ah,006h,002h,00bh,006h,002h,00ch,006h,002h	; 500F
	defb 00dh,006h,002h,00eh,006h,002h,00fh,006h,002h,010h,006h,002h,011h,006h,002h,012h	; 501F
	defb 006h,002h,013h,006h,002h,014h,006h,002h,015h,006h,002h,016h,006h,002h,017h,006h	; 502F
	defb 002h,018h,006h,001h,040h,000h,05ah,000h,00ch,04bh,050h,001h,080h,09eh,044h,001h	; 503F
	defb 002h,097h,008h,002h,016h,008h,002h,015h,008h,002h,014h,008h,002h,013h,008h,002h	; 504F
	defb 012h,008h,002h,011h,008h,002h,010h,008h,002h,00fh,008h,002h,00eh,008h,002h,00dh	; 505F
	defb 008h,002h,00ch,008h,002h,00bh,008h,002h,00ah,008h,002h,009h,008h,002h,008h,008h	; 506F
	defb 044h,003h,002h,007h,008h,002h,006h,008h,002h,005h,008h,002h,004h,008h,002h,005h	; 507F
	defb 008h,002h,006h,008h,002h,007h,008h,002h,008h,008h,002h,009h,008h,002h,00ah,008h	; 508F
	defb 002h,00bh,008h,002h,00ch,008h,002h,00dh,008h,002h,00eh,008h,002h,00fh,008h,002h	; 509F
	defb 010h,008h,002h,011h,008h,002h,012h,008h,002h,013h,008h,002h,014h,008h,002h,015h	; 50AF
	defb 008h,002h,016h,008h,002h,017h,008h,002h,018h,008h,002h,019h,008h,002h,01ah,008h	; 50BF
	defb 002h,01bh,008h,002h,01ch,008h,002h,01dh,008h,002h,01eh,008h,002h,01fh,008h,001h	; 50CF
	defb 040h,000h,05ah,000h,00ch,0e7h,050h,001h,080h,09eh,044h,001h,002h,094h,00dh,002h	; 50DF
	defb 013h,00dh,002h,012h,00dh,002h,011h,00dh,002h,011h,00dh,002h,010h,00dh,002h,00fh	; 50EF
	defb 00dh,002h,00eh,00dh,002h,00dh,00dh,002h,00ch,00dh,002h,00bh,00dh,002h,00ah,00dh	; 50FF
	defb 044h,003h,002h,009h,00dh,002h,008h,00dh,002h,007h,00dh,002h,006h,00dh,002h,005h	; 510F
	defb 00dh,002h,004h,00dh,002h,004h,00dh,002h,004h,00dh,002h,004h,00dh,002h,006h,00dh	; 511F
	defb 002h,007h,00dh,002h,008h,00dh,002h,009h,00dh,002h,00ah,00dh,002h,00bh,00dh,002h	; 512F
	defb 00ch,00dh,002h,00dh,00dh,002h,00eh,00dh,002h,00fh,00dh,002h,010h,00dh,002h,011h	; 513F
	defb 00dh,002h,012h,00dh,002h,013h,00dh,002h,014h,00dh,002h,015h,00dh,002h,016h,00dh	; 514F
	defb 002h,017h,00dh,002h,018h,00dh,002h,019h,00dh,002h,01ah,00dh,002h,01bh,00dh,002h	; 515F
	defb 01ch,00dh,002h,01dh,00dh,002h,01eh,00dh,002h,01fh,00dh,001h,040h,000h,05ah,000h	; 516F
	defb 00ch,083h,051h,001h,080h,09fh,044h,002h,001h,040h,000h,003h,09eh,05dh,003h,01ch	; 517F
	defb 05dh,003h,01ah,05dh,003h,018h,05dh,003h,016h,05dh,003h,018h,05dh,003h,016h,05dh	; 518F
	defb 003h,014h,05dh,003h,012h,05dh,003h,010h,05dh,003h,00eh,05dh,003h,00ch,05dh,003h	; 519F
	defb 00ah,05dh,003h,008h,05dh,003h,006h,05dh,003h,004h,05dh,003h,002h,05dh,003h,000h	; 51AF
	defb 05dh,003h,000h,05dh,003h,000h,05dh,003h,000h,05dh,003h,000h,05dh,003h,000h,05dh	; 51BF
	defb 003h,000h,05dh,003h,000h,05dh,003h,000h,05dh,003h,000h,05dh,003h,000h,05dh,003h	; 51CF
	defb 000h,05dh,003h,000h,05dh,003h,000h,05dh,003h,000h,05dh,003h,000h,05dh,003h,000h	; 51DF
	defb 05dh,003h,000h,05dh,003h,000h,05dh,003h,000h,05dh,003h,000h,05dh,003h,000h,05dh	; 51EF
	defb 003h,000h,05dh,00ch,000h,05dh,05ah,000h,00ch,00bh,052h,001h,080h,09fh,044h,001h	; 51FF
	defb 003h,080h,05dh,003h,000h,05dh,003h,000h,05dh,003h,000h,05dh,003h,000h,05dh,003h	; 520F
	defb 000h,05dh,003h,000h,05dh,003h,000h,05dh,003h,000h,05dh,003h,000h,05dh,003h,000h	; 521F
	defb 05dh,003h,000h,05dh,003h,000h,05dh,003h,000h,05dh,003h,000h,05dh,003h,000h,05dh	; 522F
	defb 003h,000h,05dh,003h,000h,05dh,003h,000h,05dh,003h,000h,05dh,003h,000h,05dh,003h	; 523F
	defb 002h,05dh,003h,004h,05dh,003h,006h,05dh,003h,008h,05dh,003h,00ah,05dh,003h,00ch	; 524F
	defb 05dh,003h,00eh,05dh,003h,010h,05dh,003h,012h,05dh,003h,014h,05dh,003h,016h,05dh	; 525F
	defb 003h,018h,05dh,003h,01ah,05dh,003h,01ch,05dh,003h,01eh,05dh,003h,01eh,05dh,003h	; 526F
	defb 01eh,05dh,003h,01eh,05dh,003h,01eh,05dh,00ch,01eh,05dh,05ah,000h,00ch,090h,052h	; 527F
	defb 001h,080h,09fh,044h,001h,002h,08fh,013h,002h,00eh,013h,002h,00ch,013h,002h,00ah	; 528F
	defb 013h,002h,009h,013h,002h,008h,013h,002h,007h,013h,002h,006h,013h,002h,005h,013h	; 529F
	defb 002h,004h,013h,002h,003h,013h,002h,002h,013h,008h,000h,013h,044h,003h,008h,002h	; 52AF
	defb 013h,002h,004h,013h,002h,008h,013h,002h,00ah,013h,002h,00ch,013h,002h,00eh,013h	; 52BF
	defb 002h,010h,013h,002h,012h,013h,002h,014h,013h,002h,016h,013h,002h,018h,013h,002h	; 52CF
	defb 01ah,013h,002h,01ch,013h,001h,040h,000h,05ah,000h,00ch,0edh,052h,001h,080h,09fh	; 52DF
	defb 044h,003h,044h,002h,002h,08fh,013h,002h,00eh,013h,002h,00ch,013h,002h,00ah,013h	; 52EF
	defb 002h,009h,013h,002h,008h,013h,002h,007h,013h,002h,006h,013h,002h,005h,013h,002h	; 52FF
	defb 004h,013h,002h,003h,013h,002h,002h,013h,008h,000h,013h,044h,003h,008h,002h,013h	; 530F
	defb 002h,006h,013h,002h,008h,013h,002h,00ah,013h,002h,00ch,013h,002h,00eh,013h,002h	; 531F
	defb 010h,013h,002h,012h,013h,002h,014h,013h,002h,016h,013h,002h,018h,013h,002h,01ah	; 532F
	defb 013h,002h,01ch,013h,001h,040h,000h,05ah,000h,00ch,04ch,053h,001h,080h,09fh,044h	; 533F
	defb 003h,002h,08ah,013h,002h,009h,013h,002h,008h,013h,002h,007h,013h,002h,005h,013h	; 534F
	defb 002h,004h,013h,002h,003h,013h,002h,002h,013h,010h,001h,013h,002h,002h,013h,002h	; 535F
	defb 004h,013h,002h,006h,013h,002h,008h,013h,002h,00ch,013h,002h,00eh,013h,002h,010h	; 536F
	defb 013h,002h,012h,013h,002h,014h,013h,002h,016h,013h,002h,018h,013h,002h,01ah,013h	; 537F
	defb 001h,040h,000h,05ah,000h,00ch,098h,053h,001h,080h,09eh,044h,002h,018h,084h,01fh	; 538F
	defb 044h,003h,030h,004h,01fh,001h,040h,000h,05ah,000h,00ch,0adh,053h,001h,080h,09eh	; 539F
	defb 044h,001h,018h,084h,01fh,044h,003h,030h,004h,01fh,001h,040h,000h,05ah,000h,00ah	; 53AF
	defb 0c2h,053h,001h,080h,098h,044h,003h,006h,086h,0c8h,030h,082h,0c9h,001h,040h,000h	; 53BF
	defb 05ah,000h	; 53CF
; EffectBank18Allowed [C] bitmap: numbers $20 to $59
EffectBank18Allowed:
	defb 000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0c0h,000h,000h,000h,000h	; 53D1
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 53E1
; EffectBank1AAllowed [C] bitmap: numbers $11 to $8B
EffectBank1AAllowed:
	defb 000h,000h,07fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 53F1
	defb 0ffh,0f0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5401
; EffectBank18 [C] 205 records of 11 bytes: priority, start, end, repeats, repeat start and end, volume and side; also read by the music (I)
EffectBank18:
	defb 008h,064h,01ah,0c2h,01ah,000h,000h,006h,0ffh,005h,0d4h,008h,080h,016h,0ffh,016h	; 5411
	defb 000h,000h,006h,0ffh,005h,0dfh,010h,07dh,017h,08bh,017h,000h,000h,006h,0ffh,005h	; 5421
	defb 0d6h,00ch,09ch,017h,0b0h,017h,000h,000h,006h,0ffh,005h,0d0h,00eh,0e0h,019h,0ffh	; 5431
	defb 019h,000h,000h,006h,0ffh,005h,0dfh,00ch,0b0h,01ch,005h,01dh,000h,000h,006h,0ffh	; 5441
	defb 005h,0dfh,00ch,059h,01dh,0aah,01dh,010h,059h,01dh,0aah,01dh,0dfh,00ch,0abh,01dh	; 5451
	defb 0c2h,01dh,000h,000h,006h,0ffh,005h,0d4h,00ch,033h,01fh,07ah,01fh,000h,000h,006h	; 5461
	defb 0ffh,005h,0dfh,00ch,0cbh,020h,00ah,021h,000h,000h,006h,0ffh,005h,0dfh,00ch,0d9h	; 5471
	defb 022h,009h,023h,010h,0d9h,022h,009h,023h,0dah,00ch,08dh,024h,0b8h,024h,010h,08dh	; 5481
	defb 024h,0b8h,024h,0dfh,00ch,0b9h,024h,0e2h,024h,010h,0b9h,024h,0e2h,024h,0dfh,00ch	; 5491
	defb 0e6h,008h,005h,009h,010h,0e6h,008h,005h,009h,0dfh,008h,000h,026h,059h,026h,000h	; 54A1
	defb 000h,000h,0ffh,0ffh,0dfh,00ch,015h,007h,046h,007h,000h,000h,000h,0ffh,0ffh,0d8h	; 54B1
	defb 001h,000h,026h,047h,026h,000h,000h,000h,0ffh,0ffh,0dfh,001h,048h,026h,08fh,026h	; 54C1
	defb 000h,000h,000h,0ffh,0ffh,0dfh,001h,090h,026h,0c5h,026h,000h,000h,000h,0ffh,0ffh	; 54D1
	defb 0dfh,001h,0c6h,026h,0e6h,026h,008h,0c6h,026h,0e6h,026h,0dfh,001h,0e7h,026h,003h	; 54E1
	defb 027h,000h,000h,000h,0ffh,0ffh,0dfh,001h,004h,027h,019h,027h,000h,000h,000h,0ffh	; 54F1
	defb 0ffh,0dfh,001h,01ah,027h,02dh,027h,000h,000h,000h,0ffh,0ffh,0dfh,001h,02eh,027h	; 5501
	defb 041h,027h,000h,000h,000h,0ffh,0ffh,0dfh,001h,042h,027h,0ffh,027h,000h,000h,000h	; 5511
	defb 0ffh,0ffh,0dfh,00bh,0d3h,007h,0ffh,007h,000h,000h,000h,0ffh,0ffh,09eh,00ah,0d3h	; 5521
	defb 007h,0ffh,007h,000h,000h,000h,0ffh,0ffh,0deh,00ch,0d3h,007h,0ffh,007h,000h,000h	; 5531
	defb 000h,0ffh,0ffh,05eh,00ah,04fh,01eh,09ch,01eh,000h,000h,006h,0ffh,005h,0dfh,001h	; 5541
	defb 090h,026h,0c5h,026h,000h,000h,000h,0ffh,0ffh,09ch,001h,090h,026h,0c5h,026h,000h	; 5551
	defb 000h,000h,0ffh,0ffh,05ch,010h,000h,022h,037h,022h,000h,000h,006h,0ffh,005h,0d4h	; 5561
	defb 008h,000h,000h,073h,000h,000h,000h,000h,0ffh,0ffh,0d6h,008h,046h,008h,066h,008h	; 5571
	defb 000h,000h,000h,0ffh,0ffh,0d6h,008h,0e7h,000h,04fh,001h,000h,000h,000h,0ffh,0ffh	; 5581
	defb 0d6h,010h,0c9h,005h,0dfh,005h,000h,000h,000h,0ffh,0ffh,0dah,00ch,0bch,003h,0cfh	; 5591
	defb 003h,000h,000h,000h,0ffh,0ffh,0d6h,010h,0e8h,003h,0ffh,003h,000h,000h,000h,0ffh	; 55A1
	defb 0ffh,0d6h,00ch,0b4h,005h,0c8h,005h,000h,000h,000h,0ffh,0ffh,0dch,010h,0e8h,003h	; 55B1
	defb 0ffh,003h,000h,000h,000h,0ffh,0ffh,0d4h,00ch,0c7h,001h,0dah,001h,000h,000h,000h	; 55C1
	defb 0ffh,0ffh,0dfh,00ch,0a6h,008h,0c3h,008h,000h,000h,000h,0ffh,0ffh,0dch,00ch,074h	; 55D1
	defb 006h,0aah,006h,000h,000h,000h,0ffh,0ffh,0dah,010h,0b8h,001h,0c6h,001h,000h,000h	; 55E1
	defb 000h,0ffh,0ffh,0d8h,00ch,0c7h,001h,0dah,001h,000h,000h,000h,0ffh,0ffh,0deh,00ch	; 55F1
	defb 0e8h,003h,0ffh,003h,000h,000h,000h,0ffh,0ffh,0d6h,00ch,0bdh,002h,014h,003h,000h	; 5601
	defb 000h,000h,0ffh,0ffh,0dch,00ch,0dbh,001h,0ffh,001h,000h,000h,000h,0ffh,0ffh,0dfh	; 5611
	defb 00ah,09ah,004h,0e5h,004h,000h,000h,000h,0ffh,0ffh,09fh,00bh,09ah,004h,0e5h,004h	; 5621
	defb 000h,000h,000h,0ffh,0ffh,05fh,00ah,050h,001h,0b7h,001h,000h,000h,000h,0ffh,0ffh	; 5631
	defb 0dah,008h,074h,005h,0b3h,005h,000h,000h,000h,0ffh,0ffh,0dfh,008h,047h,007h,076h	; 5641
	defb 007h,000h,000h,000h,0ffh,0ffh,0deh,008h,074h,000h,0e6h,000h,000h,000h,000h,0ffh	; 5651
	defb 0ffh,0dfh,010h,0b8h,001h,0c6h,001h,000h,000h,000h,0ffh,0ffh,0d8h,00ch,0b4h,005h	; 5661
	defb 0c8h,005h,000h,000h,000h,0ffh,0ffh,0dch,00ch,015h,003h,06bh,003h,000h,000h,000h	; 5671
	defb 0ffh,0ffh,0dch,00ch,000h,008h,022h,008h,000h,000h,000h,0ffh,0ffh,0d4h,00ch,0abh	; 5681
	defb 006h,0e1h,006h,000h,000h,000h,0ffh,0ffh,0ceh,00ch,0a6h,007h,0d2h,007h,000h,000h	; 5691
	defb 000h,0ffh,0ffh,0dah,00ah,015h,003h,06bh,003h,000h,000h,000h,0ffh,0ffh,09ch,00bh	; 56A1
	defb 015h,003h,06bh,003h,000h,000h,000h,0ffh,0ffh,05ch,00ah,000h,004h,04dh,004h,000h	; 56B1
	defb 000h,000h,0ffh,0ffh,0dch,00ah,000h,006h,03ch,006h,000h,000h,000h,0ffh,0ffh,0d9h	; 56C1
	defb 008h,06ch,003h,0bbh,003h,000h,000h,000h,0ffh,0ffh,0dch,008h,087h,008h,0a5h,008h	; 56D1
	defb 000h,000h,000h,0ffh,0ffh,0dch,008h,030h,005h,073h,005h,000h,000h,000h,0ffh,0ffh	; 56E1
	defb 0dch,00ch,0abh,01dh,0c2h,01dh,000h,000h,006h,0ffh,005h,0d4h,00ch,067h,008h,086h	; 56F1
	defb 008h,000h,000h,000h,0ffh,0ffh,0d8h,010h,0b8h,001h,0c6h,001h,000h,000h,000h,0ffh	; 5701
	defb 0ffh,0d6h,00ch,067h,008h,086h,008h,000h,000h,000h,0ffh,0ffh,0d8h,00ch,0e6h,004h	; 5711
	defb 02fh,005h,000h,000h,000h,0ffh,0ffh,0deh,00ch,023h,008h,045h,008h,000h,000h,000h	; 5721
	defb 0ffh,0ffh,0d6h,00ch,015h,007h,046h,007h,000h,000h,000h,0ffh,0ffh,0dah,00ch,015h	; 5731
	defb 007h,046h,007h,000h,000h,000h,0ffh,0ffh,0dah,00ch,023h,008h,045h,008h,000h,000h	; 5741
	defb 000h,0ffh,0ffh,0d6h,00ch,0e0h,005h,0ffh,005h,000h,000h,000h,0ffh,0ffh,0d6h,00ch	; 5751
	defb 0a6h,007h,0d2h,007h,000h,000h,000h,0ffh,0ffh,0dah,00ah,000h,022h,037h,022h,000h	; 5761
	defb 000h,006h,0ffh,005h,098h,00bh,000h,022h,037h,022h,000h,000h,006h,0ffh,005h,058h	; 5771
	defb 00ch,0d0h,003h,0e7h,003h,000h,000h,000h,0ffh,0ffh,0d8h,00ch,067h,008h,086h,008h	; 5781
	defb 000h,000h,000h,0ffh,0ffh,0deh,00ah,04eh,004h,099h,004h,000h,000h,000h,0ffh,0ffh	; 5791
	defb 0dch,00bh,077h,007h,0a5h,007h,000h,000h,000h,0ffh,0ffh,0dch,00bh,03dh,006h,073h	; 57A1
	defb 006h,000h,000h,000h,0ffh,0ffh,0dch,00ch,0b4h,005h,0c8h,005h,000h,000h,000h,0ffh	; 57B1
	defb 0ffh,0dah,00ch,0d3h,007h,0ffh,007h,000h,000h,000h,0ffh,0ffh,0dch,00ah,063h,002h	; 57C1
	defb 0bch,002h,000h,000h,000h,0ffh,0ffh,0dah,00ch,000h,002h,062h,002h,000h,000h,000h	; 57D1
	defb 0ffh,0ffh,0d8h,00ch,0e2h,006h,014h,007h,000h,000h,000h,0ffh,0ffh,0d2h,00bh,026h	; 57E1
	defb 009h,05ch,009h,000h,000h,000h,0ffh,0ffh,0d8h,00bh,05dh,009h,080h,009h,000h,000h	; 57F1
	defb 000h,0ffh,0ffh,0d8h,00bh,081h,009h,089h,009h,000h,000h,000h,0ffh,0ffh,0d8h,00bh	; 5801
	defb 08ah,009h,0e3h,009h,000h,000h,000h,0ffh,0ffh,0d8h,00bh,0e4h,009h,0f0h,009h,000h	; 5811
	defb 000h,000h,0ffh,0ffh,0d8h,00ch,0f1h,009h,0ffh,009h,000h,000h,000h,0ffh,0ffh,0d8h	; 5821
	defb 001h,000h,00ah,06fh,00ah,000h,000h,000h,0ffh,0ffh,0dfh,001h,070h,00ah,0dch,00ah	; 5831
	defb 000h,000h,000h,0ffh,0ffh,0dfh,001h,0ddh,00ah,03eh,00bh,000h,000h,000h,0ffh,0ffh	; 5841
	defb 0dfh,001h,03fh,00bh,099h,00bh,000h,000h,000h,0ffh,0ffh,0dfh,001h,09ah,00bh,0f1h	; 5851
	defb 00bh,000h,000h,000h,0ffh,0ffh,0dfh,001h,0f2h,00bh,0ffh,00bh,000h,000h,000h,0ffh	; 5861
	defb 0ffh,0dfh,001h,000h,00ch,055h,00ch,000h,000h,000h,0ffh,0ffh,0dfh,001h,056h,00ch	; 5871
	defb 0a7h,00ch,000h,000h,000h,0ffh,0ffh,0dfh,001h,0a8h,00ch,0f3h,00ch,000h,000h,000h	; 5881
	defb 0ffh,0ffh,0dfh,001h,0f4h,00ch,03dh,00dh,000h,000h,000h,0ffh,0ffh,0dfh,001h,03eh	; 5891
	defb 00dh,085h,00dh,000h,000h,000h,0ffh,0ffh,0dfh,001h,086h,00dh,0cdh,00dh,000h,000h	; 58A1
	defb 000h,0ffh,0ffh,0dfh,001h,0ceh,00dh,0d9h,00dh,000h,000h,000h,0ffh,0ffh,0dfh,001h	; 58B1
	defb 0dah,00dh,0e5h,00dh,000h,000h,000h,0ffh,0ffh,0dfh,001h,0e6h,00dh,0ffh,00dh,000h	; 58C1
	defb 000h,000h,0ffh,0ffh,0dfh,001h,000h,00eh,040h,00eh,000h,000h,000h,0ffh,0ffh,0dfh	; 58D1
	defb 001h,041h,00eh,078h,00eh,000h,000h,000h,0ffh,0ffh,0dfh,001h,079h,00eh,0a1h,00eh	; 58E1
	defb 000h,000h,000h,0ffh,0ffh,0dfh,001h,0a2h,00eh,0c3h,00eh,000h,000h,000h,0ffh,0ffh	; 58F1
	defb 0dfh,001h,0c4h,00eh,0e4h,00eh,000h,000h,000h,0ffh,0ffh,0dfh,001h,0e5h,00eh,004h	; 5901
	defb 00fh,000h,000h,000h,0ffh,0ffh,0dfh,001h,005h,00fh,023h,00fh,000h,000h,000h,0ffh	; 5911
	defb 0ffh,0dfh,001h,024h,00fh,03fh,00fh,000h,000h,000h,0ffh,0ffh,0dfh,001h,040h,00fh	; 5921
	defb 05bh,00fh,000h,000h,000h,0ffh,0ffh,0dfh,001h,05ch,00fh,076h,00fh,000h,000h,000h	; 5931
	defb 0ffh,0ffh,0dfh,001h,077h,00fh,08fh,00fh,000h,000h,000h,0ffh,0ffh,0dfh,001h,090h	; 5941
	defb 00fh,0a8h,00fh,000h,000h,000h,0ffh,0ffh,0dfh,001h,0a9h,00fh,0c0h,00fh,000h,000h	; 5951
	defb 000h,0ffh,0ffh,0dfh,001h,0c1h,00fh,0d8h,00fh,000h,000h,000h,0ffh,0ffh,0dfh,001h	; 5961
	defb 0d9h,00fh,0f0h,00fh,000h,000h,000h,0ffh,0ffh,0dfh,001h,0f1h,00fh,0ffh,00fh,000h	; 5971
	defb 000h,000h,0ffh,0ffh,0dfh,001h,0f1h,00fh,0ffh,00fh,000h,000h,000h,0ffh,0ffh,0dfh	; 5981
	defb 001h,0f1h,00fh,0ffh,00fh,000h,000h,000h,0ffh,0ffh,0dfh,001h,0f1h,00fh,0ffh,00fh	; 5991
	defb 000h,000h,000h,0ffh,0ffh,0dfh,001h,000h,010h,029h,010h,0ffh,015h,010h,029h,010h	; 59A1
	defb 0dfh,001h,02ah,010h,055h,010h,0ffh,03eh,010h,055h,010h,0dfh,001h,056h,010h,0a0h	; 59B1
	defb 010h,0ffh,083h,010h,0a0h,010h,0dfh,001h,0a1h,010h,0dfh,010h,0ffh,0beh,010h,0dfh	; 59C1
	defb 010h,0dfh,001h,0e0h,010h,012h,011h,0ffh,0f2h,010h,012h,011h,0dfh,001h,013h,011h	; 59D1
	defb 03ch,011h,0ffh,022h,011h,03ch,011h,0dfh,001h,03dh,011h,062h,011h,0ffh,04ah,011h	; 59E1
	defb 062h,011h,0dfh,001h,063h,011h,080h,011h,0ffh,06ch,011h,080h,011h,0dfh,001h,081h	; 59F1
	defb 011h,0a1h,011h,0ffh,090h,011h,0a1h,011h,0dfh,001h,0a2h,011h,0d5h,011h,0ffh,0b8h	; 5A01
	defb 011h,0d5h,011h,0dfh,001h,0d6h,011h,0ffh,011h,0ffh,0e6h,011h,0ffh,011h,0dfh,001h	; 5A11
	defb 000h,012h,01fh,012h,0ffh,00dh,012h,01fh,012h,0dfh,001h,020h,012h,04ch,012h,0ffh	; 5A21
	defb 036h,012h,04ch,012h,0dfh,001h,04dh,012h,082h,012h,0ffh,066h,012h,082h,012h,0dfh	; 5A31
	defb 001h,083h,012h,0adh,012h,0ffh,098h,012h,0adh,012h,0dfh,001h,0aeh,012h,0dch,012h	; 5A41
	defb 0ffh,0c2h,012h,0dch,012h,0dfh,001h,0ddh,012h,00ah,013h,0ffh,0f1h,012h,00ah,013h	; 5A51
	defb 0dfh,001h,00bh,013h,034h,013h,0ffh,01eh,013h,034h,013h,0dfh,001h,035h,013h,063h	; 5A61
	defb 013h,0ffh,048h,013h,063h,013h,0dfh,001h,064h,013h,092h,013h,0ffh,07ah,013h,092h	; 5A71
	defb 013h,0dfh,001h,093h,013h,0c0h,013h,0ffh,0a6h,013h,0c0h,013h,0dfh,001h,0c1h,013h	; 5A81
	defb 0edh,013h,0ffh,0cbh,013h,0edh,013h,0dfh,001h,0eeh,013h,0ffh,013h,000h,000h,000h	; 5A91
	defb 0ffh,0ffh,0dfh,001h,000h,014h,013h,014h,000h,000h,000h,0ffh,0ffh,0dfh,001h,014h	; 5AA1
	defb 014h,026h,014h,000h,000h,000h,0ffh,0ffh,0dfh,001h,027h,014h,039h,014h,000h,000h	; 5AB1
	defb 000h,0ffh,0ffh,0dfh,001h,03ah,014h,04bh,014h,000h,000h,000h,0ffh,0ffh,0dfh,001h	; 5AC1
	defb 04ch,014h,05dh,014h,000h,000h,000h,0ffh,0ffh,0dfh,001h,05eh,014h,06fh,014h,000h	; 5AD1
	defb 000h,000h,0ffh,0ffh,0dfh,001h,070h,014h,080h,014h,000h,000h,000h,0ffh,0ffh,0dfh	; 5AE1
	defb 001h,081h,014h,090h,014h,000h,000h,000h,0ffh,0ffh,0dfh,001h,091h,014h,0a0h,014h	; 5AF1
	defb 000h,000h,000h,0ffh,0ffh,0dfh,001h,0a1h,014h,0b0h,014h,000h,000h,000h,0ffh,0ffh	; 5B01
	defb 0dfh,001h,0b1h,014h,0bfh,014h,000h,000h,000h,0ffh,0ffh,0dfh,001h,0c0h,014h,0deh	; 5B11
	defb 014h,0ffh,0cdh,014h,0deh,014h,0dfh,001h,0dfh,014h,004h,015h,0ffh,0f1h,014h,004h	; 5B21
	defb 015h,0dfh,001h,005h,015h,028h,015h,000h,000h,000h,0ffh,0ffh,0dfh,001h,029h,015h	; 5B31
	defb 04ch,015h,000h,000h,000h,0ffh,0ffh,0dfh,001h,04dh,015h,070h,015h,000h,000h,000h	; 5B41
	defb 0ffh,0ffh,0dfh,001h,071h,015h,094h,015h,000h,000h,000h,0ffh,0ffh,0dfh,001h,095h	; 5B51
	defb 015h,0b8h,015h,000h,000h,000h,0ffh,0ffh,0dfh,001h,0b9h,015h,0dch,015h,000h,000h	; 5B61
	defb 000h,0ffh,0ffh,0dfh,001h,0ddh,015h,0ffh,015h,000h,000h,000h,0ffh,0ffh,0dfh,001h	; 5B71
	defb 000h,016h,03fh,016h,000h,000h,000h,0ffh,0ffh,0dfh,001h,040h,016h,07fh,016h,000h	; 5B81
	defb 000h,000h,0ffh,0ffh,0dfh,001h,080h,016h,08dh,016h,000h,000h,000h,0ffh,0ffh,0dfh	; 5B91
	defb 001h,08eh,016h,09eh,016h,000h,000h,000h,0ffh,0ffh,0dfh,001h,09fh,016h,0bdh,016h	; 5BA1
	defb 000h,000h,000h,0ffh,0ffh,0dfh,001h,0beh,016h,0cfh,016h,000h,000h,000h,0ffh,0ffh	; 5BB1
	defb 0dfh,001h,0d0h,016h,0ffh,016h,000h,000h,000h,0ffh,0ffh,0dfh,001h,000h,000h,0ffh	; 5BC1
	defb 001h,000h,000h,000h,0ffh,0ffh,0dfh,001h,000h,002h,0ffh,003h,000h,000h,000h,0ffh	; 5BD1
	defb 0ffh,0dfh,001h,000h,004h,0ffh,005h,000h,000h,000h,0ffh,0ffh,0dfh,001h,000h,006h	; 5BE1
	defb 0ffh,007h,000h,000h,000h,0ffh,0ffh,0dfh,001h,000h,008h,0ffh,009h,000h,000h,000h	; 5BF1
	defb 0ffh,0ffh,0dfh,001h,000h,00ah,0ffh,00bh,000h,000h,000h,0ffh,0ffh,0dfh,001h,000h	; 5C01
	defb 00ch,0ffh,00dh,000h,000h,000h,0ffh,0ffh,0dfh,001h,000h,00eh,0ffh,00fh,000h,000h	; 5C11
	defb 000h,0ffh,0ffh,0dfh,001h,000h,010h,0ffh,011h,000h,000h,000h,0ffh,0ffh,0dfh,001h	; 5C21
	defb 000h,012h,0ffh,013h,000h,000h,000h,0ffh,0ffh,0dfh,001h,000h,014h,0ffh,015h,000h	; 5C31
	defb 000h,000h,0ffh,0ffh,0dfh,001h,000h,016h,0ffh,017h,000h,000h,000h,0ffh,0ffh,0dfh	; 5C41
	defb 001h,000h,018h,0ffh,019h,000h,000h,000h,0ffh,0ffh,0dfh,001h,000h,01ah,0ffh,01bh	; 5C51
	defb 000h,000h,000h,0ffh,0ffh,0dfh,001h,000h,01ch,0ffh,01dh,000h,000h,000h,0ffh,0ffh	; 5C61
	defb 0dfh,001h,000h,01eh,0ffh,01fh,000h,000h,000h,0ffh,0ffh,0dfh,001h,000h,020h,0ffh	; 5C71
	defb 021h,000h,000h,000h,0ffh,0ffh,0dfh,001h,000h,022h,0ffh,023h,000h,000h,000h,0ffh	; 5C81
	defb 0ffh,0dfh,001h,000h,024h,0ffh,025h,000h,000h,000h,0ffh,0ffh,0dfh,001h,000h,026h	; 5C91
	defb 0ffh,027h,000h,000h,000h,0ffh,0ffh,0dfh,010h,07bh,01fh,0c0h,01fh,000h,000h,006h	; 5CA1
	defb 0ffh,005h,0cch,00ch,06ah,023h,099h,023h,000h,000h,006h,0ffh,005h,0d8h,006h,0b9h	; 5CB1
	defb 024h,0b9h,024h,000h,000h,006h,0ffh,005h,0c0h,007h,0b9h,024h,0b9h,024h,000h,000h	; 5CC1
	defb 006h,0ffh,005h,0c0h,008h,0b9h,024h,0b9h,024h,000h,000h,006h,0ffh,005h,0c0h	; 5CD1
; EffectBank1A [C] 140 records, same format
EffectBank1A:
	defb 001h,000h,006h,073h,006h,000h,000h,006h,0ffh,005h,0d0h,001h,000h,006h,073h,006h	; 5CE0
	defb 000h,000h,006h,0ffh,005h,0d0h,001h,000h,006h,073h,006h,000h,000h,006h,0ffh,005h	; 5CF0
	defb 0d0h,001h,000h,006h,073h,006h,000h,000h,006h,0ffh,005h,0d0h,001h,000h,006h,073h	; 5D00
	defb 006h,000h,000h,006h,0ffh,005h,0d0h,001h,000h,006h,073h,006h,000h,000h,006h,0ffh	; 5D10
	defb 005h,0d0h,001h,000h,006h,073h,006h,000h,000h,006h,0ffh,005h,0d0h,001h,000h,006h	; 5D20
	defb 073h,006h,000h,000h,006h,0ffh,005h,0d0h,001h,000h,006h,073h,006h,000h,000h,006h	; 5D30
	defb 0ffh,005h,0d0h,001h,000h,006h,073h,006h,000h,000h,006h,0ffh,005h,0d0h,001h,000h	; 5D40
	defb 006h,073h,006h,000h,000h,006h,0ffh,005h,0d0h,001h,000h,006h,073h,006h,000h,000h	; 5D50
	defb 006h,0ffh,005h,0d0h,001h,000h,006h,073h,006h,000h,000h,006h,0ffh,005h,0d0h,001h	; 5D60
	defb 000h,006h,073h,006h,000h,000h,006h,0ffh,005h,0d0h,001h,000h,006h,073h,006h,000h	; 5D70
	defb 000h,006h,0ffh,005h,0d0h,001h,000h,006h,073h,006h,000h,000h,006h,0ffh,005h,0d0h	; 5D80
	defb 001h,000h,006h,073h,006h,000h,000h,006h,0ffh,005h,0d0h,008h,09dh,01eh,0e8h,01eh	; 5D90
	defb 000h,000h,006h,0ffh,005h,0dah,008h,02fh,024h,05dh,024h,000h,000h,006h,0ffh,005h	; 5DA0
	defb 0d8h,008h,0b1h,017h,0ffh,017h,000h,000h,006h,0ffh,005h,0dah,00bh,080h,025h,0a5h	; 5DB0
	defb 025h,000h,000h,006h,0ffh,005h,0d8h,00ah,0c3h,01ah,01eh,01bh,000h,000h,006h,0ffh	; 5DC0
	defb 005h,09ah,00bh,0c3h,01ah,01eh,01bh,000h,000h,006h,0ffh,005h,05ah,00eh,0c4h,025h	; 5DD0
	defb 0e1h,025h,000h,000h,006h,0ffh,005h,0d7h,00ch,0c4h,025h,0e1h,025h,000h,000h,006h	; 5DE0
	defb 0ffh,005h,0dah,00ch,059h,025h,07fh,025h,000h,000h,006h,0ffh,005h,0d6h,008h,00bh	; 5DF0
	defb 021h,04ah,021h,000h,000h,006h,0ffh,005h,0dfh,008h,00bh,025h,031h,025h,000h,000h	; 5E00
	defb 006h,0ffh,005h,0dfh,008h,07ah,01bh,0d2h,01bh,000h,000h,006h,0ffh,005h,0dfh,00ch	; 5E10
	defb 038h,022h,06fh,022h,000h,000h,006h,0ffh,005h,0d4h,00ch,06ah,023h,099h,023h,000h	; 5E20
	defb 000h,006h,0ffh,005h,0d8h,00ch,08dh,024h,0b8h,024h,000h,000h,006h,0ffh,005h,0d8h	; 5E30
	defb 00ch,058h,01ch,0afh,01ch,000h,000h,006h,0ffh,005h,09ah,00ch,058h,01ch,0afh,01ch	; 5E40
	defb 000h,000h,006h,0ffh,005h,05ah,00ch,006h,009h,025h,009h,000h,000h,000h,0ffh,0ffh	; 5E50
	defb 0dch,00ah,04bh,021h,083h,021h,000h,000h,006h,0ffh,005h,0ceh,010h,070h,022h,0a6h	; 5E60
	defb 022h,000h,000h,006h,0ffh,005h,0dch,008h,000h,018h,075h,018h,000h,000h,006h,0ffh	; 5E70
	defb 005h,0d6h,008h,000h,024h,02eh,024h,000h,000h,006h,0ffh,005h,0d6h,008h,000h,01ah	; 5E80
	defb 063h,01ah,000h,000h,006h,0ffh,005h,0d8h,00ah,0d2h,023h,0ffh,023h,000h,000h,006h	; 5E90
	defb 0ffh,005h,09fh,00bh,0d2h,023h,0ffh,023h,000h,000h,006h,0ffh,005h,05fh,00ch,0bch	; 5EA0
	defb 021h,0d6h,021h,000h,000h,006h,0ffh,005h,0dch,008h,000h,020h,044h,020h,020h,000h	; 5EB0
	defb 020h,017h,020h,0d6h,00ah,074h,006h,0aah,006h,000h,000h,000h,0ffh,0ffh,09ah,00bh	; 5EC0
	defb 074h,006h,0aah,006h,000h,000h,000h,0ffh,0ffh,05ah,008h,089h,020h,0cah,020h,000h	; 5ED0
	defb 000h,006h,0ffh,005h,0d8h,008h,0d3h,01bh,0ffh,01bh,000h,000h,006h,0ffh,005h,0d8h	; 5EE0
	defb 008h,076h,018h,0e2h,018h,000h,000h,006h,0ffh,005h,0dch,00ch,0c1h,01fh,0d9h,01fh	; 5EF0
	defb 000h,000h,006h,0ffh,005h,0dfh,00ch,0b6h,023h,0d1h,023h,014h,0b6h,023h,0d1h,023h	; 5F00
	defb 0dah,00ch,08ch,017h,09bh,017h,000h,000h,006h,0ffh,005h,0dch,00ch,09ah,023h,0b5h	; 5F10
	defb 023h,000h,000h,006h,0ffh,005h,0dah,00ah,0c3h,01dh,0dch,01dh,000h,000h,006h,0ffh	; 5F20
	defb 005h,09fh,00bh,0c3h,01dh,0dch,01dh,000h,000h,006h,0ffh,005h,05fh,008h,000h,01eh	; 5F30
	defb 04eh,01eh,000h,000h,006h,0ffh,005h,0d8h,008h,00ah,023h,039h,023h,000h,000h,006h	; 5F40
	defb 0ffh,005h,0d8h,008h,000h,01ch,057h,01ch,000h,000h,006h,0ffh,005h,0d8h,00ch,0b5h	; 5F50
	defb 019h,0c8h,019h,000h,000h,006h,0ffh,005h,0d8h,00ah,0c6h,026h,0e6h,026h,008h,0c6h	; 5F60
	defb 026h,0e6h,026h,0dfh,00ch,05dh,009h,080h,009h,000h,000h,000h,0ffh,0ffh,0dfh,00ch	; 5F70
	defb 015h,007h,046h,007h,000h,000h,000h,0ffh,0ffh,0d8h,00ch,0e3h,024h,00ah,025h,000h	; 5F80
	defb 000h,006h,0ffh,005h,0dch,00ch,0a7h,022h,0d8h,022h,000h,000h,006h,0ffh,005h,0d2h	; 5F90
	defb 00bh,0e4h,009h,0f0h,009h,00ah,0e4h,009h,0f0h,009h,0dch,008h,01fh,01bh,079h,01bh	; 5FA0
	defb 000h,000h,006h,0ffh,005h,0deh,008h,0d7h,021h,0ffh,021h,000h,000h,006h,0ffh,005h	; 5FB0
	defb 0deh,008h,04fh,019h,0b4h,019h,000h,000h,006h,0ffh,005h,0deh,00ch,0e8h,003h,0ffh	; 5FC0
	defb 003h,000h,000h,000h,0ffh,0ffh,0dah,00ch,01ah,027h,02dh,027h,000h,000h,000h,0ffh	; 5FD0
	defb 0ffh,0deh,00ch,0a6h,025h,0c3h,025h,000h,000h,006h,0ffh,005h,0d8h,00ah,032h,025h	; 5FE0
	defb 058h,025h,008h,032h,025h,058h,025h,09ah,00bh,032h,025h,058h,025h,008h,032h,025h	; 5FF0
	defb 058h,025h,05ah,00ch,0c9h,019h,0dfh,019h,000h,000h,006h,0ffh,005h,0d4h,00ah,0c4h	; 6000
	defb 008h,0e5h,008h,000h,000h,000h,0ffh,0ffh,09ah,00bh,0c4h,008h,0e5h,008h,000h,000h	; 6010
	defb 000h,0ffh,0ffh,05ah,00bh,084h,021h,0bbh,021h,000h,000h,006h,0ffh,005h,0dah,008h	; 6020
	defb 064h,01ah,0c2h,01ah,000h,000h,006h,0ffh,005h,0dah,008h,03ah,023h,069h,023h,000h	; 6030
	defb 000h,006h,0ffh,005h,0dbh,008h,000h,017h,07ch,017h,000h,000h,006h,0ffh,005h,0dch	; 6040
	defb 00ch,059h,025h,07fh,025h,000h,000h,006h,0ffh,005h,0d6h,00ah,0e3h,024h,00ah,025h	; 6050
	defb 000h,000h,006h,0ffh,005h,09ch,00bh,0e3h,024h,00ah,025h,000h,000h,006h,0ffh,005h	; 6060
	defb 05ch,00ch,0c3h,01dh,0dch,01dh,000h,000h,006h,0ffh,005h,0dfh,00ch,081h,009h,089h	; 6070
	defb 009h,000h,000h,000h,0ffh,0ffh,0dah,00ch,0c9h,019h,0dfh,019h,000h,000h,006h,0ffh	; 6080
	defb 005h,0d6h,00ah,0f1h,009h,0ffh,009h,000h,000h,000h,0ffh,0ffh,0dfh,006h,026h,009h	; 6090
	defb 05ch,009h,000h,000h,000h,0ffh,0ffh,09eh,007h,026h,009h,05ch,009h,000h,000h,000h	; 60A0
	defb 0ffh,0ffh,05eh,00ah,02eh,027h,041h,027h,000h,000h,000h,0ffh,0ffh,0dfh,00ch,015h	; 60B0
	defb 003h,06bh,003h,000h,000h,000h,0ffh,0ffh,0d4h,010h,0e3h,018h,04eh,019h,000h,000h	; 60C0
	defb 006h,0ffh,005h,0dah,010h,0ddh,01dh,0ffh,01dh,000h,000h,006h,0ffh,005h,0deh,010h	; 60D0
	defb 0e2h,006h,014h,007h,000h,000h,000h,0ffh,0ffh,0d6h,010h,023h,008h,045h,008h,000h	; 60E0
	defb 000h,000h,0ffh,0ffh,0d4h,010h,07bh,01fh,0c0h,01fh,000h,000h,006h,0ffh,005h,0cch	; 60F0
	defb 010h,05eh,024h,08ch,024h,000h,000h,006h,0ffh,005h,0dah,010h,015h,007h,046h,007h	; 6100
	defb 000h,000h,000h,0ffh,0ffh,0d4h,00ch,0e7h,026h,003h,027h,000h,000h,000h,0ffh,0ffh	; 6110
	defb 0deh,010h,000h,022h,037h,022h,000h,000h,006h,0ffh,005h,0d4h,008h,045h,020h,088h	; 6120
	defb 020h,000h,000h,006h,0ffh,005h,0deh,008h,000h,020h,044h,020h,000h,000h,006h,0ffh	; 6130
	defb 005h,0d6h,00ah,070h,022h,0a6h,022h,000h,000h,006h,0ffh,005h,09fh,00bh,070h,022h	; 6140
	defb 0a6h,022h,000h,000h,006h,0ffh,005h,05fh,010h,05eh,024h,08ch,024h,000h,000h,006h	; 6150
	defb 0ffh,005h,0d8h,010h,0dah,01fh,0ffh,01fh,000h,000h,006h,0ffh,005h,0d6h,00ah,04fh	; 6160
	defb 01eh,09ch,01eh,000h,000h,006h,0ffh,005h,0dfh,00ah,006h,01dh,058h,01dh,000h,000h	; 6170
	defb 006h,0ffh,005h,0dfh,00ah,0d9h,022h,009h,023h,000h,000h,006h,0ffh,005h,0dch,00ch	; 6180
	defb 0d3h,007h,0ffh,007h,000h,000h,000h,0ffh,0ffh,0d8h,00ah,006h,01dh,058h,01dh,000h	; 6190
	defb 000h,006h,0ffh,005h,09fh,00bh,006h,01dh,058h,01dh,000h,000h,006h,0ffh,005h,05fh	; 61A0
	defb 009h,042h,027h,0ffh,027h,000h,000h,000h,0ffh,0ffh,0dah,00ah,0e9h,01eh,032h,01fh	; 61B0
	defb 000h,000h,006h,0ffh,005h,0d8h,00ah,04fh,01eh,09ch,01eh,000h,000h,006h,0ffh,005h	; 61C0
	defb 0dfh,00ah,04fh,01eh,09ch,01eh,000h,000h,006h,0ffh,005h,0dah,00ah,04fh,01eh,09ch	; 61D0
	defb 01eh,000h,000h,006h,0ffh,005h,0d8h,00ah,04fh,01eh,09ch,01eh,000h,000h,006h,0ffh	; 61E0
	defb 005h,0d2h,00ah,006h,01dh,058h,01dh,000h,000h,006h,0ffh,005h,0dfh,00ah,006h,01dh	; 61F0
	defb 058h,01dh,000h,000h,006h,0ffh,005h,0dah,00ah,006h,01dh,058h,01dh,000h,000h,006h	; 6200
	defb 0ffh,005h,0d8h,00ah,006h,01dh,058h,01dh,000h,000h,006h,0ffh,005h,0d2h,001h,048h	; 6210
	defb 026h,08fh,026h,000h,000h,000h,0ffh,0ffh,098h,001h,048h,026h,08fh,026h,000h,000h	; 6220
	defb 000h,0ffh,0ffh,058h,001h,000h,026h,047h,026h,000h,000h,000h,0ffh,0ffh,09fh,001h	; 6230
	defb 000h,026h,047h,026h,000h,000h,000h,0ffh,0ffh,05fh,00ch,015h,003h,06bh,003h,000h	; 6240
	defb 000h,000h,0ffh,0ffh,0dah,00ch,077h,007h,0a5h,007h,000h,000h,000h,0ffh,0ffh,09fh	; 6250
	defb 00ch,077h,007h,0a5h,007h,000h,000h,000h,0ffh,0ffh,05fh,00bh,042h,027h,0ffh,027h	; 6260
	defb 000h,000h,000h,0ffh,0ffh,098h,00ch,042h,027h,0ffh,027h,000h,000h,000h,0ffh,0ffh	; 6270
	defb 056h,008h,063h,002h,0bch,002h,000h,000h,000h,0ffh,0ffh,09eh,009h,063h,002h,0bch	; 6280
	defb 002h,000h,000h,000h,0ffh,0ffh,05eh,006h,0c6h,026h,0d7h,026h,000h,000h,000h,0ffh	; 6290
	defb 0ffh,0dfh,00ah,04eh,004h,099h,004h,000h,000h,000h,0ffh,0ffh,098h,00ah,04eh,004h	; 62A0
	defb 099h,004h,000h,000h,000h,0ffh,0ffh,058h,00ch,01ah,027h,02dh,027h,000h,000h,000h	; 62B0
	defb 0ffh,0ffh,0dfh,001h,000h,00ah,06fh,00ah,000h,000h,000h,0ffh,0ffh,0dah,00ah,04eh	; 62C0
	defb 004h,099h,004h,000h,000h,000h,0ffh,0ffh,0d6h,00ah,0a6h,008h,0c3h,008h,000h,000h	; 62D0
	defb 000h,0ffh,0ffh,0deh	; 62E0
; EffectSequenceTable [C] address of each small sequence
EffectSequenceTable:
	defb 0a2h,04bh,0c7h,04bh,04ch,04ch,0e8h,04ch,034h,04dh,0d0h,04dh,0a6h,04eh,0e7h,04eh	; 62E4
	defb 097h,04fh,0fbh,04fh,047h,050h,0e3h,050h,07fh,051h,007h,052h,08ch,052h,0e9h,052h	; 62F4
	defb 048h,053h,094h,053h,0a9h,053h,0beh,053h	; 6304
; VoiceBank19Allowed [C] empty
VoiceBank19Allowed:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 630C
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 631C
; VoiceBank1BAllowed [C] empty
VoiceBank1BAllowed:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 632C
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 633C
; VoiceBank19 [C] records of 26 bytes for ADPCM-B
VoiceBank19:
	defb 001h,000h,028h,0e3h,028h,000h,000h,028h,0ffh,027h,0b3h,06eh,080h,000h,030h,000h	; 634C
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,0e4h,028h,013h,029h,000h	; 635C
	defb 000h,028h,0ffh,027h,0b3h,06eh,080h,000h,030h,000h,000h,000h,000h,000h,000h,000h	; 636C
	defb 000h,000h,000h,000h,001h,014h,029h,05fh,029h,000h,000h,028h,0ffh,027h,0b3h,06eh	; 637C
	defb 080h,000h,030h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,060h	; 638C
	defb 029h,0ffh,029h,000h,000h,028h,0ffh,027h,0b3h,06eh,080h,000h,030h,000h,000h,000h	; 639C
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,000h,02ah,0d7h,02ah,000h,000h,028h	; 63AC
	defb 0ffh,027h,0b3h,06eh,080h,000h,030h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 63BC
	defb 000h,000h,001h,0d8h,02ah,059h,02bh,000h,000h,028h,0ffh,027h,0b3h,06eh,080h,000h	; 63CC
	defb 030h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,05ah,02bh,0a2h	; 63DC
	defb 02bh,000h,000h,028h,0ffh,027h,0b3h,06eh,080h,000h,030h,000h,000h,000h,000h,000h	; 63EC
	defb 000h,000h,000h,000h,000h,000h,001h,0a3h,02bh,0ffh,02bh,000h,000h,028h,0ffh,027h	; 63FC
	defb 0b3h,06eh,080h,000h,030h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 640C
	defb 001h,000h,02ch,07fh,02ch,000h,000h,028h,0ffh,027h,0b3h,06eh,080h,000h,030h,000h	; 641C
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,080h,02ch,0edh,02ch,000h	; 642C
	defb 000h,028h,0ffh,027h,0b3h,06eh,080h,000h,030h,000h,000h,000h,000h,000h,000h,000h	; 643C
	defb 000h,000h,000h,000h,001h,0eeh,02ch,045h,02dh,000h,000h,028h,0ffh,027h,0b3h,06eh	; 644C
	defb 080h,000h,030h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,046h	; 645C
	defb 02dh,09dh,02dh,000h,000h,028h,0ffh,027h,0b3h,06eh,080h,000h,030h,000h,000h,000h	; 646C
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,09eh,02dh,0e4h,02dh,000h,000h,028h	; 647C
	defb 0ffh,027h,0b3h,06eh,080h,000h,030h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 648C
	defb 000h,000h,001h,0e5h,02dh,0f4h,02dh,000h,000h,028h,0ffh,027h,0b3h,06eh,080h,000h	; 649C
	defb 030h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,000h,02eh,07fh	; 64AC
	defb 02eh,000h,000h,028h,0ffh,027h,0b3h,06eh,080h,000h,030h,000h,000h,000h,000h,000h	; 64BC
	defb 000h,000h,000h,000h,000h,000h,001h,080h,02eh,0ffh,02eh,000h,000h,028h,0ffh,027h	; 64CC
	defb 0b3h,06eh,080h,000h,030h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 64DC
	defb 001h,000h,02fh,07fh,02fh,000h,000h,028h,0ffh,027h,0b3h,06eh,080h,000h,030h,000h	; 64EC
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,080h,02fh,0ffh,02fh,000h	; 64FC
	defb 000h,028h,0ffh,027h,0b3h,06eh,080h,000h,030h,000h,000h,000h,000h,000h,000h,000h	; 650C
	defb 000h,000h,000h,000h,001h,000h,028h,0ffh,029h,000h,000h,028h,0ffh,027h,0b3h,06eh	; 651C
	defb 080h,000h,030h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,000h	; 652C
	defb 02ah,0ffh,02bh,000h,000h,028h,0ffh,027h,0b3h,06eh,080h,000h,030h,000h,000h,000h	; 653C
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,000h,02ch,0ffh,02dh,000h,000h,028h	; 654C
	defb 0ffh,027h,0b3h,06eh,080h,000h,030h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 655C
	defb 000h,000h,001h,000h,02eh,0ffh,02fh,000h,000h,028h,0ffh,027h,0b3h,06eh,080h,000h	; 656C
	defb 030h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 657C
dat_6588:
	defb 001h,000h,02ch,07fh,02ch,000h,000h,028h,0ffh,027h,0b3h,06eh,080h,000h,030h,000h	; 6588
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6598
dat_65A2:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 65A2
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 65B2
dat_65C2:
	defb 000h,001h,002h,003h,004h,005h,006h,007h,008h,009h,00ah,00bh,00ch,00dh,00eh,00fh	; 65C2
	defb 010h,011h,012h,013h,014h,015h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 65D2
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 65E2
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 65F2
dat_6602:
	defb 0b5h,014h,000h,000h,000h,000h,000h,000h,085h,013h,0f0h,015h,0b4h,018h,000h,000h	; 6602
	defb 000h,000h,000h,000h,04bh,017h,02ch,01ah,000h,000h,000h,000h,000h,000h,000h,000h	; 6612
	defb 08dh,029h,069h,01dh,0fch,020h,000h,000h,035h,027h,0f2h,02bh,069h,031h,000h,000h	; 6622
	defb 000h,000h,000h,000h,0b5h,02eh,02eh,034h,0b5h,01bh,025h,01fh,0f0h,022h,000h,025h	; 6632
	defb 0e5h,052h,0bch,03ah,0d8h,041h,000h,000h,065h,04eh,0c5h,057h,076h,062h,000h,000h	; 6642
	defb 000h,000h,000h,000h,000h,05dh,065h,068h,05ah,037h,030h,03eh,0b7h,045h,0ech,049h	; 6652
	defb 0d8h,0a5h,035h,075h,068h,083h,000h,000h,060h,09ch,0c4h,0aeh,065h,0c4h,000h,000h	; 6662
	defb 000h,000h,000h,000h,0eah,0b9h,00fh,0d0h,089h,06eh,020h,07ch,0cch,08bh,0dah,093h	; 6672
	defb 0fch,0dch,0b9h,0f7h	; 6682
dat_6686:
	defb 00fh,00fh,00fh,01fh,01fh,01fh,01fh,01fh,000h,000h,000h,020h,020h,020h,020h,020h	; 6686
	defb 001h,001h,001h,021h,021h,021h,021h,021h,002h,002h,002h,022h,022h,022h,022h,022h	; 6696
	defb 015h,015h,015h,023h,023h,023h,023h,023h,005h,005h,005h,005h,005h,005h,005h,005h	; 66A6
	defb 006h,006h,006h,006h,006h,006h,006h,006h,007h,007h,007h,007h,007h,007h,007h,007h	; 66B6
	defb 010h,010h,010h,010h,010h,010h,010h,010h,006h,006h,006h,006h,006h,006h,006h,006h	; 66C6
	defb 007h,007h,007h,007h,007h,007h,007h,007h,009h,009h,009h,009h,009h,009h,009h,009h	; 66D6
	defb 012h,012h,012h,012h,012h,012h,012h,012h,03ch,03ch,03ch,03ch,03ch,03ch,03ch,03ch	; 66E6
	defb 03dh,03dh,03dh,03dh,03dh,03dh,03dh,03dh,03eh,03eh,03eh,03eh,03eh,03eh,03eh,03eh	; 66F6
	defb 045h,045h,045h,045h,045h,045h,045h,045h,040h,040h,040h,041h,041h,041h,041h,041h	; 6706
	defb 042h,042h,042h,043h,043h,043h,043h,043h,044h,044h,044h,044h,044h,044h,044h,044h	; 6716
	defb 045h,045h,045h,045h,045h,045h,045h,045h,046h,046h,046h,046h,046h,046h,046h,046h	; 6726
dat_6736:
	defb 08dh,029h,069h,01dh,0fch,020h,000h,000h,035h,027h,0f2h,02bh,069h,031h,000h,000h	; 6736
	defb 000h,000h,000h,000h,0b5h,02eh,02eh,034h,0b5h,01bh,025h,01fh,0f0h,022h,000h,025h	; 6746
	defb 0e5h,052h,0bch,03ah,0d8h,041h,000h,000h,065h,04eh,0c5h,057h,076h,062h,000h,000h	; 6756
	defb 000h,000h,000h,000h,000h,05dh,065h,068h,05ah,037h,030h,03eh,0b7h,045h,0ech,049h	; 6766
	defb 0d8h,0a5h,035h,075h,068h,083h,0fch,0dch,060h,09ch,0c4h,0aeh,065h,0c4h,000h,000h	; 6776
	defb 000h,000h,000h,000h,0eah,0b9h,00fh,0d0h,089h,06eh,020h,07ch,0cch,08bh,0dah,093h	; 6786
	defb 08dh,029h,069h,01dh,0fch,020h,000h,000h,035h,027h,0f2h,02bh,069h,031h,000h,000h	; 6796
	defb 000h,000h,000h,000h,0b5h,02eh,02eh,034h,0b5h,01bh,025h,01fh,0f0h,022h,000h,025h	; 67A6
	defb 0e5h,052h,0bch,03ah,0d8h,041h,000h,000h,065h,04eh,0c5h,057h,076h,062h,000h,000h	; 67B6
	defb 000h,000h,000h,000h,000h,05dh,065h,068h,05ah,037h,030h,03eh,0b7h,045h,0ech,049h	; 67C6
	defb 0d8h,0a5h,035h,075h,068h,083h,0fch,0dch,060h,09ch,0c4h,0aeh,065h,0c4h,000h,000h	; 67D6
	defb 000h,000h,000h,000h,0eah,0b9h,00fh,0d0h,089h,06eh,020h,07ch,0cch,08bh,0dah,093h	; 67E6
	defb 095h,054h,06ch,03ch,088h,043h,000h,000h,015h,050h,075h,059h,026h,064h,000h,000h	; 67F6
	defb 000h,000h,000h,000h,0b0h,05eh,015h,06ah,00ah,039h,0e0h,03fh,067h,047h,09ch,04bh	; 6806
	defb 038h,0a9h,095h,078h,0c8h,086h,05ch,0e0h,0c0h,09fh,024h,0b2h,0c5h,0c7h,000h,000h	; 6816
	defb 000h,000h,000h,000h,04ah,0bdh,06fh,0d3h,0e9h,071h,080h,07fh,02ch,08fh,03ah,097h	; 6826
; CommandKinds [C] kind of each code: 1 system, 2 music, 3 effect, 4 voice, 5 SSG, 0 ignored
CommandKinds:
	defb 001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; 6836
	defb 001h,001h,001h,001h,001h,001h,000h,000h,001h,001h,001h,001h,000h,000h,000h,000h	; 6846
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,000h,002h,002h,002h,002h,002h,002h	; 6856
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,000h,000h,000h,000h,000h,000h	; 6866
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,000h,000h,000h,000h,000h,000h	; 6876
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,002h	; 6886
	defb 005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,000h,000h,000h,000h	; 6896
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,005h	; 68A6
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 68B6
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 68C6
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 68D6
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 68E6
	defb 003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h	; 68F6
	defb 003h,003h,003h,003h,003h,003h,003h,003h,003h,000h,003h,003h,003h,003h,003h,003h	; 6906
	defb 003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h	; 6916
	defb 003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,000h,000h,000h,000h,000h,000h	; 6926
; VoiceNumbers [C] number of codes $80 to $BF
VoiceNumbers:
	defb 000h,001h,002h,003h,004h,005h,006h,007h,008h,009h,00ah,00bh,00ch,00dh,00eh,00fh	; 6936
	defb 010h,011h,012h,013h,014h,015h,016h,017h,018h,019h,01ah,01bh,01ch,01dh,01eh,01fh	; 6946
	defb 012h,013h,014h,015h,024h,025h,026h,027h,028h,029h,02ah,02bh,02ch,02dh,02eh,02fh	; 6956
	defb 030h,031h,032h,033h,034h,035h,036h,037h,038h,039h,03ah,03bh,03ch,03dh,03eh,03fh	; 6966
; EffectNumbers [C] number of codes $C0 to $FF
EffectNumbers:
	defb 023h,024h,025h,026h,02bh,02ch,030h,031h,036h,037h,03ch,03dh,043h,044h,045h,046h	; 6976
	defb 04eh,04fh,050h,051h,055h,056h,057h,0d0h,0d2h,000h,0d4h,0d5h,0d6h,0d7h,0d8h,002h	; 6986
	defb 002h,00fh,0d3h,003h,0d9h,0dah,0dbh,0d1h,004h,01dh,01eh,02eh,019h,01ah,01bh,0dch	; 6996
	defb 0ddh,0deh,0dfh,0e0h,0e1h,0e2h,0e3h,0cah,0cbh,0cch,000h,000h,000h,000h,000h,000h	; 69A6
; OverrideCode [C] the one code that plays even when effects are off: $7F
OverrideCode:
	defb 07fh	; 69B6
dat_69B7:
	defb 09eh,003h,08fh,002h,0dfh,002h,000h,000h,06ah,003h,0d5h,003h,04eh,004h,000h,000h	; 69B7
	defb 000h,000h,000h,000h,010h,004h,08fh,004h,06ah,002h,0b6h,002h,00bh,003h,039h,003h	; 69C7
	defb 0b8h,003h,0a2h,002h,0f4h,002h,000h,000h,082h,003h,0f0h,003h,06ch,004h,000h,000h	; 69D7
	defb 000h,000h,000h,000h,02ch,004h,0b0h,004h,07ch,002h,0cah,002h,020h,003h,050h,003h	; 69E7
dat_69F7:
	defb 0f3h,009h,012h,00eh,089h,00ch,000h,000h,08ah,00ah,064h,009h,05eh,008h,000h,000h	; 69F7
	defb 000h,000h,000h,000h,0ddh,008h,0e6h,007h,0e8h,00eh,048h,00dh,0d5h,00bh,02bh,00bh	; 6A07
	defb 0ach,009h,0a6h,00dh,02fh,00ch,000h,000h,03fh,00ah,021h,009h,022h,008h,000h,000h	; 6A17
	defb 000h,000h,000h,000h,09eh,008h,0ach,007h,048h,00eh,0e9h,00ch,07fh,00bh,0dbh,00ah	; 6A27
; MusicData [C] music data from here on, to $13FFF of the ROM
; the bytes come from the dump (build/m1_music.bin)
	incbin "build/m1_music.bin"
