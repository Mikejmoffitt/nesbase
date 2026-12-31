;
; Init and Vectors
;
	.include	"nesbase/famicom.inc"
	.include	"nesbase/ppu.inc"
	.include	"nesbase/oam.inc"
	.include	"nesbase/vram.inc"
	.include	"nesbase/irq.inc"

	.import	v_irq, main

	.import	g_stack_tail

	.export	nb_finish

	.segment	"STACK"
s_vbl_flag:	.res 1

	.segment	"PRGFIXED"

v_nmi:
	irq_pushall

	lda	#0
	sta	s_vbl_flag
	; Disable NMI
	lda	g_ppuctrl
	and	#~(PPUCTRL_NMI_ENABLE)&$FF
	sta	PPUCTRL

	jsr	nmi_routine_dispatch

	irq_popall
	rti

nmi_routine_dispatch:
	jmp	(g_nmiaddr)

nb_finish:
	jsr	spr_finish

	lda	g_ppumask_en
	beq	@skip_nmi_wait

	lda	#$01
	sta	s_vbl_flag

	lda	g_ppuctrl
	sta	PPUCTRL
:
	lda	s_vbl_flag
	bne	:-       ; Spin here until NMI lets us through
@skip_nmi_wait:
	sta	PPUMASK  ; disable rendering (a is 0 still)

	sei

	oam_transfer
	jsr	vram_queue_poll
	jsr	ppu_poll

	cli

	inc	g_framecnt

	jmp	joypad_poll

v_reset:
	sei

	ldx	#<(g_stack_tail-1)
	txs

	; APU init
	lda	#%01000000
	sta	APUFCOUNT       ; Disable APU frame IRQ
	lda	#0
	sta	APUSTATUS       ; Mute all channels
	sta	DMC_FREQ        ; Disable DMC IRQs

	tax  ;  x = 0
@clrmem:
	sta	$000, x
	sta	$100, x
	sta	$200, x
	sta	$300, x
	sta	$400, x
	sta	$500, x
	sta	$600, x
	inx
	bne	@clrmem

	jsr	ppu_init
	jsr	vram_queue_init
	jsr	spr_init

	setirq	irq_dummy
	setnmi	nmi_dummy

	cli

	jsr	nb_finish
	jmp	main

	.segment "VECTORS"
	.addr	v_nmi
	.addr	v_reset
	.addr	v_irq
