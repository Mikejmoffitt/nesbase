	.import	ppu_init, ppu_poll, ppu_pal_load

	.importzp	g_ppumask, g_ppumask_en, g_ppuctrl
	.import		g_ppu_sx, g_ppu_sy
	.importzp	g_framecnt


; Wait for vbl (software poll)
.macro	ppu_waitvbl
	lda	#$80            ; Bit 7, VBlank activity flag
:
	bit	PPUSTATUS       ; In vblank?
	beq	:-              ; no --> go back
.endmacro

; Turn off rendering (takes effect next frame)
.macro ppu_off
	lda	#$00
	sta	g_ppumask_en
.endmacro

; Turn off rendering (immediately)
.macro ppu_off_now
	ppu_off
	ora	g_ppumask
	sta	PPUMASK
.endmacro

; Turn on rendering (takes effect next frame)
.macro ppu_on
	lda	#PPUMASK_BG_EN|PPUMASK_SPR_EN
	sta	g_ppumask_en
.endmacro

; Turn on rendering (immediately)
.macro ppu_on_now
	ppu_on
	ora	g_ppumask
	sta	PPUMASK
.endmacro

;
; Palettes
;

.macro ppu_pal_mark flags
	lda	g_pal_dirty
	ora	#flags
	sta	g_pal_dirty
.endmacro

.macro ppu_pal_mark_bg
	ppu_pal_mark %01
.endmacro

.macro ppu_pal_mark_spr
	ppu_pal_mark %10
.endmacro

.macro ppu_pal_mark_all
	ppu_pal_mark %11
.endmacro

.macro ppu_pal_load_bg paldata
	lda	#<paldata
	sta	g_addr
	lda	#>paldata
	sta	g_addr+1
	ldy	#$00
	ldx	#$10
	jsr	ppu_pal_load
	ppu_pal_mark_bg
.endmacro

.macro ppu_pal_load_spr paldata
	lda	#<(paldata-$10)
	sta	g_addr
	lda	#>(paldata-$10)
	sta	g_addr+1
	ldy	#$10
	ldx	#$10
	jsr	ppu_pal_load
	ppu_pal_mark_spr
.endmacro

.macro ppu_pal_load_all paldata
	lda	#<paldata
	sta	g_addr
	lda	#>paldata
	sta	g_addr+1
	ldy	#$00
	ldx	#$20
	jsr	ppu_pal_load
	ppu_pal_mark_all
.endmacro

; Latches the PPU address
.macro ppu_load_addr addr
;	bit	PPUSTATUS
;	lda	#(addr >> 8)
;	sta	PPUADDR
;	lda	#(addr & $FF)
;	sta	PPUADDR
.endmacro

; OAM Access macros

; for storing the accumulator (A) as a propery for the specified sprite
.macro oam_write_y idx
	sta	OAM_BASE+((idx) << 2)
.endmacro

.macro oam_write_tile idx
	sta	OAM_BASE+1+((idx) << 2)
.endmacro

.macro oam_write_attr idx
	sta	OAM_BASE+2+((idx) << 2)
.endmacro

.macro oam_write_x idx
	sta	OAM_BASE+3+((idx) << 2)
.endmacro

; Macros to provide a value or address for OAM storage
.macro oam_set_y idx, val
	lda	val
	oam_write_y idx
.endmacro

.macro oam_set_tile idx, val
	lda	val
	oam_write_tile idx
.endmacro

.macro oam_set_attr idx, val
	lda	val
	oam_write_attr idx
.endmacro

.macro oam_set_x idx, val
	lda	val
	oam_write_x idx
.endmacro
