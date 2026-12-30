
	.import		g_oam
	.importzp	g_oam_idx

.macro	oam_transfer
	lda	#>g_oam
	sta	OAMDMA
.endmacro

; Call at the start of the program to erase all sprites and reset sprite index.
	.import		spr_init

; Call to draw a single metasprite to the screen.
; g_addr:  Pointer to metasprite in g_addr
; g_temp:  X position in g_temp
; g_temp2: Y position in g_temp2
; g_temp3: Attributes (XORed with byte 3)
	.import		spr_draw

; Call at the end of the frame to hide any unused sprites and prepare for the
; next frame of rendering.
	.import		spr_finish
