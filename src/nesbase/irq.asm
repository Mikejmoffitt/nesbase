
	.exportzp	g_irqaddr
	.exportzp	g_nmiaddr

	.export	irq_dummy, nmi_dummy

	.segment	"ZEROPAGE"
g_nmiaddr:	.res 2
g_irqaddr:	.res 2

	.segment	"PRGFIXED"
irq_dummy:
	rti
nmi_dummy:
	rts
