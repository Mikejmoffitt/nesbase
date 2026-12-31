	.include	"nesbase/famicom.inc"
	.include	"nesbase/ppu.inc"
	.include	"nesbase/temp.inc"

	.exportzp	s_vram_t_write_idx
	.exportzp	g_vram_t_ptr
	.export		g_vram_t_fill_data

	.export		vram_queue_init, vram_queue_poll
	.export		vram_queue_set_ppu
	.export		vram_queue_set_buffer
	.export		vram_queue_set_repeat

; Operator byte format:

; 7654 3210
; a... .... PPU address set marker
; If PPU address:
; .v.. .... PPU post-inc mode (0 = 1, 1 = 32)
; ..r. .... Data repeat flag
; ...h hhhh High PPU address bits  (upper 3 bits fixed at %001 --> $20)
; Else:
; ..ll llll Data byte count-1 (if PPU address set marker is 0)

VRAM_OP_ADDRSET          = $80

VRAM_OP_PPU_POSTINC32    = $40
VRAM_OP_PPU_DATAREPT     = $20
VRAM_OP_PPU_HIGHBIT_MASK = $1F

VRAM_OP_DATA_COUNT_MASK = $3F
VRAM_TRANSFER_MAX_BYTES = $40

VRAM_BUFFER_BYTES = $50

	.segment	"ZEROPAGE"
s_vram_t_write_idx:	.res 1
s_vram_t_mode:		.res 1  ; 0 = data copy; 1 = data fill
g_vram_t_ptr:		.res 2

	.segment	"STACK"
; Arguments
g_vram_t_fill_data:	.res 1
s_vram_t_buffer:	.res VRAM_BUFFER_BYTES

	.segment	"PRGFIXED"

;-------------------------------------------------------------------------------
;
; VRAM queue Processing
;
;-------------------------------------------------------------------------------
vram_queue_poll:
	ldx	#$00
@outer:
	cpx	s_vram_t_write_idx
	beq	@finished

	; Read the next thing in the buffer
	lda	s_vram_t_buffer, x
	bmi	@cmd_ppu_addr  ; bit 7 --> it's a PPU address command
	inx  ; advance past command byte
	tay
	iny  ; $01-$40 range
	lda	s_vram_t_mode   ; fill mode?
	beq	@cmd_data_copy  ; no --> perform a copy
;
; Data repeat
;
@cmd_data_repeat:
	lda	s_vram_t_buffer, x  ; Fetch fill byte
:
	sta	PPUDATA
	dey
	bne	:-
	jmp	@next

;
; Data copy
;
@cmd_data_copy:
;	tya
;	and	#VRAM_OP_DATA_COUNT_MASK
;	tay  ; Y contains byte transfer count only.

:
	.repeat 4  ; just a little unrolling
	lda	s_vram_t_buffer, x
	sta	PPUDATA
	dey
	beq	@next
	inx
	.endrepeat

	jmp	:-
;
; PPU command (PPUCTRL and PPUADDR)
;
@cmd_ppu_addr:
	inx  ; advance past command byte
	; Store upper byte for some bit tests
	tay

	; Write upper address
	bit	PPUSTATUS
	and	#VRAM_OP_PPU_HIGHBIT_MASK
	ora	#$20  ; implicit nametable upper bits
	sta	PPUADDR

	; Write lower address
	lda	s_vram_t_buffer, x
	sta	PPUADDR

	; Set data mode
	tya
	and	#VRAM_OP_PPU_DATAREPT
	sta	s_vram_t_mode

	; Set up PPUCTRL for post-increment mode
	tya
	and	#VRAM_OP_PPU_POSTINC32
	beq	@h_inc
@v_inc:
	lda	g_ppuctrl
	ora	#PPUCTRL_POSTINC_32
	bne	@ppuctrl_set  ; Always taken
@h_inc:
	lda	g_ppuctrl
	and	#~(PPUCTRL_POSTINC_32)&$FF
@ppuctrl_set:
	sta	PPUCTRL
	; Fall-through to next

;
; Next command
;
@next:
	; Go to next, wrapping on depth boundary
	inx
	jmp	@outer

@finished:
	; fall-through to init to clear out write index.
vram_queue_init:
	lda	#$00
	sta	s_vram_t_write_idx
	rts

;-------------------------------------------------------------------------------

; g_vram_t_ptr:   LSB
; g_vram_t_ptr+1: MSB




; C set if not enough room is available.
vram_queue_set_ppu:
	and	#VRAM_OP_PPU_POSTINC32  ; Allow post-inc setting through
	ora	#VRAM_OP_ADDRSET  ; Mark as PPU address command
	ora	g_vram_t_ptr+1  ; bring in MSB
	and	#~($20)&$FF  ; mask out $20 from PPU address; it is implied
	; fall-through
vram_queue_set_ppu_int:
	; Check that two bytes are available in the queue.
	ldx	s_vram_t_write_idx
	cpx	#VRAM_BUFFER_BYTES-2
	bcs	vram_queue_err

	; Store MSB
	sta	s_vram_t_buffer, x
	inx
	; LSB
	lda	g_vram_t_ptr
	sta	s_vram_t_buffer, x
	inx
	stx	s_vram_t_write_idx

	clc
	rts
vram_queue_err:
	sec
	rts

;-------------------------------------------------------------------------------

; C set if not enough room is available.
vram_queue_set_buffer:
	; Space check
	tax
	sec
	sbc	#VRAM_BUFFER_BYTES
	cmp	s_vram_t_write_idx  ; if a >= write index, no space
	bcc	vram_queue_err
	txa

	; Move to the next byte
	ldx	s_vram_t_write_idx
	and	#VRAM_OP_DATA_COUNT_MASK  ; Count limit
	sec
	sbc	#$01
	sta	s_vram_t_buffer, x

	; Set buffer address
	txa	; A = X = s_vram_t_write_idx offset @ length field
	sec	; Free +1 to point to data field
	adc	#<s_vram_t_buffer  ; LSB of buffer base
	sta	g_vram_t_ptr
	lda	#>s_vram_t_buffer
	adc	#$00
	sta	g_vram_t_ptr+1

	; Set new write ptr
	txa	; Offset @ length field
	sec	; Free +1 again
	adc	#$01
	adc	s_vram_t_buffer, x  ; Add length of buffer
	sta	s_vram_t_write_idx

	clc
	rts


; Call to set up a byte repeat.
; A indicates the byte count-1 in lower bits (up to $3F), and bit 6 sets autoinc
; Set g_vram_t_fill_data to the data value.
; Set g_vram_t_ptr to the PPU address.
vram_queue_set_repeat:
	; capacity check
	ldx	s_vram_t_write_idx
	cpx	#VRAM_BUFFER_BYTES-4  ; four bytes for addr + count + data
	bcs	vram_queue_err

	tay
	and	#VRAM_OP_PPU_POSTINC32  ; allow autoinc bit only
	sta	g_temp  ; autoinc part

	lda	g_vram_t_ptr+1  ; MSB
	and	#VRAM_OP_PPU_HIGHBIT_MASK  ; mask PPU address, allow autoinc bit through
	ora	#VRAM_OP_ADDRSET|VRAM_OP_PPU_DATAREPT
	ora	g_temp  ; bring in autoinc component

	jsr	vram_queue_set_ppu_int  ; x := s_vram_t_write_idx

	; Store byte count
	tya
	and	#VRAM_OP_DATA_COUNT_MASK  ; Count limit
	sta	s_vram_t_buffer, x
	inx
	; Store fill data
	lda	g_vram_t_fill_data
	sta	s_vram_t_buffer, x
	inx

	stx	s_vram_t_write_idx

	clc
	rts

