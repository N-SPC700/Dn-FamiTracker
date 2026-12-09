;
; F4A (Famicom 4bit ADPCM) channel
;
; F4A is the last channel, after DPCM, and follows the same note protocol as DPCM in var_ch_Note:
;   1..96 = new note, $80 = already handled, $00 = note cut, $FF = note release.
; Registers: $41E0 control (RESET = $01, START = $80), $41E1 pan, $41E2/3 start, $41E4/5 end,
;            $41E9/A Delta-N, $41EB level.
; Key on writes RESET, pan, start, end, Delta-N, level, START; cut and release write RESET only
; while a sample is started. Note end and rests write nothing.
;
; Instrument record (written by CInstrumentF4A::Compile):
;   +0 CHAN_F4A, +1/+2 start, +3/+4 end, +5 pan register, +6.. Delta-N (16 bit) for each note 0..95
;

F4A_CTRL     = $41E0
F4A_PAN      = $41E1
F4A_START    = $41E2
F4A_END      = $41E4
F4A_DELTA    = $41E9
F4A_LEVEL    = $41EB
F4A_CMD_RESET = $01
F4A_CMD_START = $80

F4A_REC_START = 1
F4A_REC_PAN   = 5
F4A_REC_DELTA = 6

ft_update_f4a:
	ldx #F4A_OFFSET
	lda var_ch_Note, x
	beq @Cut
	bmi @Special

	; new note: A = note + 1
	tay
	lda var_f4a_InstHi				; no instrument selected: nothing to play
	beq @Handled
	sta var_Temp_Pointer + 1
	lda var_f4a_InstLo
	sta var_Temp_Pointer
	tya
	asl a							; A = note + 1; the Delta-N of note n (0-based) is at +6 + n * 2 = +4 + A * 2
	clc
	adc #(F4A_REC_DELTA - 2)
	sta var_Temp					; Delta-N offset

	lda #F4A_CMD_RESET
	sta F4A_CTRL
	ldy #F4A_REC_PAN
	lda (var_Temp_Pointer), y
	sta F4A_PAN
	ldy #F4A_REC_START
	lda (var_Temp_Pointer), y
	sta F4A_START
	iny
	lda (var_Temp_Pointer), y
	sta F4A_START + 1
	iny
	lda (var_Temp_Pointer), y
	sta F4A_END
	iny
	lda (var_Temp_Pointer), y
	sta F4A_END + 1
	ldy var_Temp
	lda (var_Temp_Pointer), y
	sta F4A_DELTA
	iny
	lda (var_Temp_Pointer), y
	sta F4A_DELTA + 1

	lda var_ch_VolColumn, x			; level = volume * 17 (volume is 0..15)
	lsr a
	lsr a
	lsr a
	and #$0F
	sta var_Temp
	asl a
	asl a
	asl a
	asl a
	ora var_Temp
	sta F4A_LEVEL
	lda #F4A_CMD_START
	sta F4A_CTRL
	lda #$01
	sta var_f4a_Playing
@Handled:
	lda #$80
	sta var_ch_Note, x
	rts

@Special:
	cmp #$FF
	bne @Return						; $80: nothing to do
	lda #$80						; release
	sta var_ch_Note, x
	bne @Reset						; always
@Cut:
	lda #$80
	sta var_ch_Note, x
@Reset:
	lda var_f4a_Playing
	beq @Return
	lda #F4A_CMD_RESET
	sta F4A_CTRL
	lda #$00
	sta var_f4a_Playing
@Return:
	rts
