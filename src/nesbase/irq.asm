
	.export	g_irqaddr

	.export	irq_dummy_isr

	.segment	"BSS"
g_irqaddr:	.res 2

	.segment	"PRGFIXED"
irq_dummy_isr:
	rti
