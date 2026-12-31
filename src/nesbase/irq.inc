
	.importzp	g_irqaddr  ; IRQ ISR. Ends in rti!
	.importzp	g_nmiaddr  ; NMI function. Ends in rts!
	.import		irq_dummy, nmi_dummy

.macro	irq_pushall
	php  ; P
	pha  ; A
	txa  ; X
	pha
	tya  ; Y
	pha
.endmacro

.macro	irq_popall
	pla  ; Y
	tay
	pla  ; X
	tax
	pla  ; A
	plp  ; P
.endmacro

.macro	setirq	irqaddr
	lda	#<irqaddr
	sta	g_irqaddr
	lda	#>irqaddr
	sta	g_irqaddr+1
.endmacro

; Set an NMI callback function./
.macro	setnmi	nmiaddr
	lda	#<nmiaddr
	sta	g_nmiaddr
	lda	#>nmiaddr
	sta	g_nmiaddr+1
.endmacro
