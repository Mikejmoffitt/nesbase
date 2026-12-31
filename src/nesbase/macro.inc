;
; General programming macros
;

; Dispatches by state (no*2) in X to the table following the macro.
; Trashes g_addr
.macro jptbl2_x
	lda	:+, x
	sta	g_addr
	lda	1+:+, x
	sta	g_addr+1
	jmp	(g_addr)
:
.endmacro

.macro jptbl_a
	asl	a
	tax
	jptbl2_x
.endmacro
