
	.import		g_oam
	.import		g_oam_y, g_oam_tile, g_oam_attr, g_oam_x
	.importzp	g_oam_idx
	.importzp	g_oam_rem

;
; Manual Sprite Manipulation
;

; Use oam_freechk or test g_oam_rem to see if sprites remain, and then just
; load g_oam_idx into x and freely write to g_oam.

; g_oam_y

; Requests a sprite slot, and places the sprite index into Y if available.
; Branches to `skiplbl` if there are no sprites left.
.macro	oam_req skiplbl
	lda	g_oam_rem
	beq	skiplbl
	dec	g_oam_rem
	lda	g_oam_idx  ; 3 t
	tay
	clc                ; 2 t
	adc	#$04       ; 2 t (+2?)
	sta	g_oam_idx  ; 3 t
.endmacro

;
; Metasprite functions
;

; Call to draw a single metasprite to the screen.
; g_addr:  Pointer to metasprite in g_addr
; g_temp:  X position in g_temp
; g_temp2: Y position in g_temp2
; g_temp3: Attributes (XORed with byte 3)
	.import		spr_draw

;
; Basic Functions
;

; Call at the start of the program to erase all sprites and reset sprite index.
	.import		spr_init

; Call at the end of the frame to hide any unused sprites and prepare for the
; next frame of rendering.
	.import		spr_finish

; Initiates OAM DMA. For system use.
.macro	oam_transfer
	lda	#>g_oam
	sta	OAMDMA
.endmacro
