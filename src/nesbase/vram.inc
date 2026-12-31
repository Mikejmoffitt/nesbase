
VRAM_T_POSTINC32 = $40

; Initializes buffers and vars for the VRAM queue.
	.import		vram_queue_init

; Call once per frame to process queued VRAM transfers.
	.import		vram_queue_poll

; Call to queue a PPU address set.
; Set g_vram_t_ptr to the PPU address in question.
; Set A to $00 for a post-inc of 1, or $40 for a post-inc of 32.
; You should call this at least once before queueing a transfer.
; bcs for error case (no buffer space)
	.import		vram_queue_set_ppu

; Call to queue a transfer buffer.
; A indicates the requested buffer size.
; Sets g_vram_t_ptr to the address within the buffer.
; bcs for error case (no buffer space)
	.import		vram_queue_set_buffer

; Call to set up a byte repeat.
; A indicates the byte count.
; Set g_vram_t_fill_data to the data value.
; Set g_vram_t_ptr to the PPU address.
; bcs for error case (no buffer space)
	.import		vram_queue_set_repeat

	.importzp	g_vram_t_ptr
	.import		g_vram_t_fill_data

; Sets g_vram_t_ptr to the specified constant PPU VRAM address.
.macro	vram_t_set_ppu_addr addr
	lda	#(addr)>>8  ; MSB
	sta	g_vram_t_ptr+1
	lda	#(addr)&$FF  ; LSB
	sta	g_vram_t_ptr
.endmacro

; Prepare a VRAM transfer buffer.
; addr: immediate PPU address
; vertical: if non-zero, PPU post-increment is 32-bytes (vertical on NT).
; g_vram_t_ptr is clobbered to store the PPU destination address.
.macro	vram_t_set_ppu addr, vertical
	vram_t_set_ppu_addr addr
	.if	vertical = 0
	lda	#$00
	.else
	lda	#VRAM_T_POSTINC32
	.endif
	jsr	vram_queue_set_ppu
.endmacro

; Get a handle to a newly allocated VRAM transfer buffer.
; The resulting address is loaded into g_vram_t_ptr.w.
; bytes: immediate byte count ($01-$40)
.macro	vram_t_set_buffer bytes
	lda	#bytes
	jsr	vram_queue_set_buffer
.endmacro

; Fills a region.
; bytes: count ($01-$40).
; vertical: if non-zero, PPU post-increment is 32-bytes (vertical on NT).
.macro	vram_t_fill addr, value, bytes, vertical
	vram_t_set_ppu_addr addr
	lda	#value
	sta	g_vram_t_fill_data
	.if	vertical = 0
	lda	#(bytes-1)
	.else
	lda	#(bytes-1)|VRAM_T_POSTINC32
	.endif
	jsr	vram_queue_set_repeat
.endmacro
