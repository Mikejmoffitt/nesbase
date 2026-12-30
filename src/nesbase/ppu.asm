;
; PPU Routines and Memory.
;
	.export		ppu_init, ppu_poll, ppu_pal_load

	.export		g_ppumask, g_ppumask_en, g_ppuctrl
	.export		g_ppu_sx, g_ppu_sy
	.export		g_pal_dirty, g_pal
	.exportzp	g_framecnt

	.include	"nesbase/famicom.inc"
	.include	"nesbase/temp.inc"
	.include	"nesbase/vram.inc"

; Copies of nominal ppumask and ppuctrl values.
	.segment	"BSS"
g_ppumask:	.res 1
g_ppumask_en:	.res 1
g_ppuctrl:	.res 1
g_ppu_sx:	.res 1
g_ppu_sy:	.res 1

g_pal_dirty:	.res 1
g_pal:		.res $20

	.segment	"ZEROPAGE"
g_framecnt:	.res 1

	.segment	"PRGFIXED"

ppu_init:
	lda	#0
	sta	PPUCTRL
	sta	PPUMASK

	; VRAM clear $2000-$3FFF (covers nt/attr/palette+mirrors)
	bit	PPUSTATUS
	lda	#($2000 >> 8)
	sta	PPUADDR
	lda	#($2000 & $FF)
	sta	PPUADDR
	ldx	#$00
; $100 * $20 bytes
@clr_outer:
	lda	#$00
; 32-byte inner loop
	ldy	#$E0
@clr_inner:
	sta	PPUDATA
	iny	
	bne	@clr_inner
	inx
	bne	@clr_outer

	lda	#$80            ; Bit 7, VBlank activity flag
:
	bit	PPUSTATUS       ; In vblank?
	beq	:-              ; no --> go back

	lda	#PPUCTRL_DEFAULT
	sta	g_ppuctrl
	sta	PPUCTRL
	lda	#PPUMASK_DEFAULT
	sta	g_ppumask
	lda	#PPUMASK_BG_EN|PPUMASK_SPR_EN
	sta	g_ppumask_en
	ora	g_ppumask
	sta	PPUMASK

	rts

palcopy_sub:
	.repeat	4
	lda	g_pal
	sta	PPUDATA
	inx
	.repeat	3
	lda	g_pal, x
	sta	PPUDATA
	inx
	.endrepeat
	.endrepeat
	rts

ppu_poll:
; Palette update

; 1-byte postinc
	lda	#$00
	sta	PPUCTRL
	ldy	g_pal_dirty
@pal0:  ; BG

	tya
	ror	a
	tay
	bcc	@pal1

	bit	PPUSTATUS
	lda	#(VRAM_PAL_BG >> 8)
	sta	PPUADDR
	lda	#(VRAM_PAL_BG & $FF)
	sta	PPUADDR
	ldx	#$00
	jsr	palcopy_sub
@pal1:  ; SPR

	tya
	ror	a
	bcc	@pal2
	bit	PPUSTATUS
	lda	#(VRAM_PAL_SPR >> 8)
	sta	PPUADDR
	lda	#(VRAM_PAL_SPR & $FF)
	sta	PPUADDR
	ldx	#$10  ; sprite colors
	jsr	palcopy_sub
@pal2:
	lda	#$00
	sta	g_pal_dirty

; static scroll
	bit	PPUSTATUS
	lda	g_ppu_sx
	sta	PPUSCROLL
	lda	g_ppu_sy
	sta	PPUSCROLL

; enable display
	lda	g_ppumask
	ora	g_ppumask_en
	sta	PPUMASK

; put back PPUCTRL
	lda	g_ppuctrl
	sta	PPUCTRL

	rts

; loads 16 bytes of palette data.
; g_addr = source data pointer
; Y = offset (source and dest)
; X = count
ppu_pal_load:
:
	lda	(g_addr), y
	sta	g_pal, y
	iny
	dex
	bne	:-
	rts
