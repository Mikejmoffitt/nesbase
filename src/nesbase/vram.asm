	.include	"nesbase/famicom.inc"
	.include	"nesbase/ppu.inc"

	.exportzp	g_vram_t_write_idx, g_vram_t_mode
	.exportzp	g_vram_t_ptr
	.exportzp	g_vram_t_fill_data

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
; ...h hhhh High PPU address bits
; Else:
; ..ll llll Data byte count (if PPU address set marker is 0)

VRAM_OP_ADDRSET          = $80

VRAM_OP_PPU_POSTINC32    = $40
VRAM_OP_PPU_DATAREPT     = $20
VRAM_OP_PPU_HIGHBIT_MASK = $1F

VRAM_OP_DATA_COUNT_MASK = $3F
VRAM_TRANSFER_MAX_BYTES = $40

	.segment	"ZEROPAGE"
g_vram_t_write_idx:	.res 1
g_vram_t_mode:		.res 1  ; 0 = data copy; 1 = data fill
; Arguments
g_vram_t_ptr:		.res 2
g_vram_t_fill_data:	.res 1

	.segment	"BSS"
	.align	$100
s_vram_t_buffer:	.res $100

	.segment	"PRGFIXED"

;
;
;
vram_queue_poll:
	ldx	#$00
@outer:
	cpx	g_vram_t_write_idx
	beq	@finished
; Read the next thing in the buffer
	lda	s_vram_t_buffer, x
	bmi	@is_ppu_cmd
	tay
	lda	g_vram_t_mode
	beq	@is_bytes_list
; Data repeat
	tya  ; Get byte count
	inx
	lda	s_vram_t_buffer, x  ; Get data

:
	sta	PPUDATA
	dey
	bne	:-
	jmp	@next

; Data copy
@is_bytes_list:
	tya
	inx
	and	#VRAM_OP_DATA_COUNT_MASK
	tay	; Y contains byte transfer count.

@byte_copy_top:
	.repeat 4
	lda	s_vram_t_buffer, x
	sta	PPUDATA
	dey
	beq	@next
	inx
	.endrepeat

	jmp	@byte_copy_top

; PPU command (PPUCTRL and PPUADDR)
@is_ppu_cmd:
	; Store upper byte for some bit tests
	tay
	; Write upper address
	bit	PPUSTATUS
	and	#VRAM_OP_PPU_HIGHBIT_MASK
	ora	#$20
	sta	PPUADDR
	; Write lower address
	inx
	lda	s_vram_t_buffer, x
	sta	PPUADDR
	; Set data mode
	tya
	and	#VRAM_OP_PPU_DATAREPT
	sta	g_vram_t_mode
	; Set up PPUCTRL
	tya
	and	#VRAM_OP_PPU_POSTINC32
	beq	@set_ppuctrl_h_inc
@set_ppuctrl_v_inc:
	lda	g_ppuctrl
	ora	#PPUCTRL_POSTINC_32  ; Set post-inc bit to add 32
	sta	PPUCTRL
	bne	@next  ; Always taken
@set_ppuctrl_h_inc:
	lda	g_ppuctrl
	and	#~(PPUCTRL_POSTINC_32)&$FF  ; Clear post-inc bit to add 1
	sta	PPUCTRL
	; Fall-through to next
@next:
	; Go to next, wrapping on depth boundary
	inx
	bne	@outer
	beq	@outer
;	jmp	@outer

@finished:
	; Put back PPUCTRL how we found it.
	lda	g_ppuctrl
	sta	PPUCTRL
	; fall-through to init to clear out indices.
vram_queue_init:
	lda	#$00
	sta	g_vram_t_write_idx
	rts

; C set if not enough room is available.
vram_queue_set_ppu:
	and	#VRAM_OP_PPU_POSTINC32  ; Allow post-inc setting through
	ora	#VRAM_OP_ADDRSET  ; Mark as PPU address command
	ora	g_vram_t_ptr
	and	#~($20)&$FF  ; mask out $20 from PPU address; it is implied
	; fall-through
vram_queue_set_ppu_int:
	; Check that two bytes are available in the queue.
	ldx	g_vram_t_write_idx
	cpx	#$100-2
	bcs	vram_queue_err

	sta	s_vram_t_buffer, x
	inx
	lda	g_vram_t_ptr+1
	sta	s_vram_t_buffer, x
	inx
	stx	g_vram_t_write_idx

	clc
	rts
vram_queue_err:
	sec
	rts
	

; C set if not enough room is available.
vram_queue_set_buffer:
	; Space check
	tax
	eor	#$FF
	cmp	g_vram_t_write_idx  ; if a >= write index, no space
	bcc	vram_queue_err
	txa

	; Move to the next byte
	ldx	g_vram_t_write_idx
	and	#VRAM_OP_DATA_COUNT_MASK  ; Count limit
	sta	s_vram_t_buffer, x

	; Set buffer address
	txa	; A = X = g_vram_t_write_idx offset @ length field
	sec	; Free +1 to point to data field
	adc	#<s_vram_t_buffer  ; LSB of buffer base
	sta	g_vram_t_ptr
	lda	#>s_vram_t_buffer
	adc	#$00
	sta	g_vram_t_ptr+1

	; Set new write ptr
	txa	; Offset @ length field
	sec	; Free +1 again
	adc	s_vram_t_buffer, x  ; Add length of buffer
	sta	g_vram_t_write_idx

	clc
	rts


; Call to set up a byte repeat.
; A indicates the byte count in lower bits (up to $3F), and bit 6 sets autoinc
; Set g_vram_t_fill_data to the data value.
; Set g_vram_t_ptr to the PPU address.
vram_queue_set_repeat:
	; capacity check
	ldx	g_vram_t_write_idx
	cpx	#$100-4  ; four bytes for addr + count + data
	bcs	vram_queue_err

	tay
	and	#VRAM_OP_PPU_POSTINC32  ; allow autoinc bit only
	ora	g_vram_t_ptr
	and	#VRAM_OP_PPU_POSTINC32|VRAM_OP_PPU_HIGHBIT_MASK  ; mask PPU address, allow autoinc bit through
	ora	#VRAM_OP_ADDRSET|VRAM_OP_PPU_DATAREPT
	jsr	vram_queue_set_ppu_int  ; x := g_vram_t_write_idx

	; Store byte count
	tya
	and	#VRAM_OP_DATA_COUNT_MASK  ; Count limit
	sta	s_vram_t_buffer, x
	inx
	lda	g_vram_t_fill_data
	sta	s_vram_t_buffer, x
	inx
	stx	g_vram_t_write_idx

	clc
	rts

