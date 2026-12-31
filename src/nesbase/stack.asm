	.export	g_stack, g_stack_tail

	.segment	"STACK"
g_stack:	.res	$80  ; stack size is reduced to let us abuse the space for the palette.
g_stack_tail:
