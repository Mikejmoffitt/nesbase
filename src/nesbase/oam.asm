; The sprite system either lets for simple "dumb" sprite draws or more involved
; mappings.

; Animation mapping format:
; Four bytes per sprite:
; 0: relative Y position (from origin).  Set to $FF to end the list.
; 1: Tile ID
; 2: Attributes; XORed with attributes provided when drawing.
; 3: relative X position

	.export		spr_init, spr_draw, spr_finish

	.export		g_oam
	.export		g_oam_y, g_oam_tile, g_oam_attr, g_oam_x
	.exportzp	g_oam_idx, g_oam_rem

SPR_COUNT = 64

; -----------------------------------------------------------------------------
	.include	"nesbase/famicom.inc"
	.include	"nesbase/ppu.inc"
	.include	"nesbase/temp.inc"

	.segment	"ZEROPAGE"
g_oam_idx:              .res 1  ; offset into sprite table.
g_oam_rem:              .res 1  ; reloaded to SPR_COUNT at frame start.

	.segment	"OAM_LIST"
g_oam:			.res $100
g_oam_y    = g_oam
g_oam_tile = g_oam+1
g_oam_attr = g_oam+2
g_oam_x    = g_oam+3

	.segment	"PRGFIXED"

spr_finish:
	ldy	g_oam_rem
	ldx	g_oam_idx

sprite_hide_all_sub:
	lda	#$FF  ; sprite Y constant
:
	sta	g_oam, x
	inx
	inx
	inx
	inx

	dey
	bne	:-
	; Stagger sprite insert index by frame count*16
	lda	g_framecnt
	asl
	asl
	asl
	asl
	sta	g_oam_idx
	lda	#SPR_COUNT
	sta	g_oam_rem
	rts

spr_init:
	ldx	#$00
	stx	g_oam_idx
	ldy	#SPR_COUNT
	jmp	sprite_hide_all_sub

; -----------------------------------------------------------------------------
; The sprite drawing functions are replicated four times to account for
; flip / no flip variants. All parts are done with macros so the actual
; routine variants are easy to read.
; -----------------------------------------------------------------------------

.macro	draw_kernel_y_noflip
	lda	(g_addr), y
	; Look for end marker and bail out if found
	cmp	#$80
	beq	@draw_finished
	clc
	adc	g_temp2
	sta	g_oam, x
	iny
	inx
.endmacro

.macro	draw_kernel_tile_attr_full
	; Byte 1 - Tile
	lda	(g_addr), y
	sta	g_oam, x
	iny
	inx

	; Byte 2 - Attributes
	lda	(g_addr), y
	eor	g_temp3
	sta	g_oam, x
	iny
	inx
.endmacro

; Requires the draw loop context to have a @top label declared.
.macro	draw_kernel_x_noflip
	lda	(g_addr), y
	clc
	adc	g_temp
	sta	g_oam, x
	; Wrap detection.
	ror	a
	eor	(g_addr), y
	bpl	:+
	; If sprite clips:
	lda	#$FF  ; Hide the sprite bt moving Y down
	sta	g_oam-3, x
:
	iny
	inx
	jmp	@top
.endmacro

.macro	draw_kernel_x_flip
	lda	#$00
	sec
	sbc	(g_addr), y
	sta	g_temp4
	clc
	adc	g_temp
	sta	g_oam, x
	; Wrap detection.
	ror	a
	eor	g_temp4
	bpl	:+
	; If sprite clips:
	lda	#$FF  ; Hide the sprite bt moving Y down
	sta	g_oam-3, x
:
	iny
	inx
	jmp	@top
.endmacro

.macro	draw_kernel_finished
@draw_finished:
	stx	g_oam_idx
	rts
.endmacro

spr_draw:
	; g_addr2 will point to the OAM buffer
	ldx	g_oam_idx
	ldy	#$00
; TODO: load g_temp3, bmi into Y flip
	lda	g_temp3
	and	#$40
	beq	draw_noflip
draw_xflip:
	; X gets offset by a tile width to the left.
	lda	g_temp
	sec
	sbc	#$08
	sta	g_temp
@top:
	draw_kernel_y_noflip
	draw_kernel_tile_attr_full
	draw_kernel_x_flip
	draw_kernel_finished
draw_noflip:
@top:
	draw_kernel_y_noflip
	draw_kernel_tile_attr_full
	draw_kernel_x_noflip
	draw_kernel_finished

