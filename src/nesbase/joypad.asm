	.include	"nesbase/famicom.inc"
	.include	"nesbase/temp.inc"
	.include	"nesbase/ppu.inc"
	.include	"nesbase/vram.inc"

	.export		g_pad_now, g_pad_prev, g_pad_pos

	.export		joypad_poll

	.segment	"STACK"
g_pad_now:	.res 2
g_pad_prev:	.res 2
g_pad_pos:	.res 2

	.segment	"PRGFIXED"


.macro	JOY_MAKE_EDGES	argnow, argprev, argpos
	lda	argprev
	eor	#$FF
	and	argnow
	sta	argpos
.endmacro

; Reads controller. Reliable when DMC is playing.
; Out: A=buttons held, A button in bit 0
joypad_poll:
	; Back up previous ones for edge comparisons
	lda	g_pad_now
	sta	g_pad_prev
	lda	g_pad_now+1
	sta	g_pad_prev+1
	; Get first reading
	jsr	read_joypad_sub
:
	; Save previous reading
	lda	g_pad_now
	sta	g_temp
	lda	g_pad_now+1
	sta	g_temp2

	; Read again and compare. If they differ,
	; read again.
	jsr	read_joypad_sub
	lda	g_pad_now
	cmp	g_temp
	bne	:-
	lda	g_pad_now+1
	cmp	g_temp2
	bne	:-

	; Generate edges
	JOY_MAKE_EDGES	g_pad_now, g_pad_prev, g_pad_pos
	JOY_MAKE_EDGES	g_pad_now+1, g_pad_prev+1, g_pad_pos+1
	rts


read_joypad_sub:
	; Strobe
	lda	#1
	sta	JOY1
	sta	g_pad_now+1
	lsr	a
	sta	JOY1
:
	lda	JOY1
	and	#$03
	cmp	#$01
	rol	g_pad_now
	lda	JOY2
	and	#$03
	cmp	#$01
	rol	g_pad_now+1
	bcc	:-
	rts
