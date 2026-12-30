;
; General programming macros
;

; Dispatches by index in A to the table following the macro.
; Trashes g_addr
.macro jptbl
	asl	a
	tax
	lda	:+, x
	sta	g_addr
	lda	1+:+, x
	sta	g_addr+1
	jmp	(g_addr)
:
.endmacro
