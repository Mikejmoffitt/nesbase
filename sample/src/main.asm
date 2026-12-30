;
; NESBase Hello World Sample
;
	.include	"nesbase/nesbase.inc"

; -----------------------------------------------------------------------------

	.export		main
	.export		v_irq

	.segment	"BSS"
s_bg_color:	.res 1

	.segment	"PRGFIXED"

v_irq:
	rti

main:
	ppu_pal_load_bg  paldat_bg

	lda	#$20
	sta	s_bg_color

	lda	#$90
	sta	g_ppu_sy

	print_at 11, 14, hello_str_en
	print_at 12, 15, hello_str_ja

	ppu_on

@main_loop:
	; slide the text in from the top.
	lda	g_ppu_sy
	lsr
	sta	g_temp
	lsr
	clc
	adc	g_temp
	sta	g_ppu_sy  ; 3/4 the previous value


	; push A to cycle the background color.
	lda	#BTN_A
	bit	g_pad_pos
	beq	:+
	inc	s_bg_color
	lda	s_bg_color
	sta	g_pal
	ppu_pal_mark_bg
:

	; use the d-pad to move the scroll around.
	lda	#BTN_LEFT
	bit	g_pad_now
	beq	:+
	inc	g_ppu_sx
:
	lda	#BTN_RIGHT
	bit	g_pad_now
	beq	:+
	dec	g_ppu_sx
:

	jsr	nb_finish
	jmp	@main_loop

; palette data
paldat_bg:
	.byte	$0F, $30, $21, $0C
	.byte	$0F, $30, $25, $04
	.byte	$0F, $30, $23, $30
	.byte	$0F, $30, $23, $30

; string data
hello_str_en:
	.byte	"Hello World!", 0
hello_str_ja:
	.byte	"ヘロー　ワールド!", 0
