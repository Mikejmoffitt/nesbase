
	.import	g_irqaddr
	.import	irq_dummy_isr

.macro	setirq	irqaddr
	lda	#<irqaddr
	sta	g_irqaddr
	lda	#>irqaddr
	sta	g_irqaddr+1
.endmacro

