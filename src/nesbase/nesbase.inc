;
; NESBase Application Interface
;
	.ifndef	NESBASE_NESBASE_INC
	.define	NESBASE_NESBASE_INC

	.include	"nesbase/famicom.inc"
	.include	"nesbase/temp.inc"
	.include	"nesbase/joypad.inc"
	.include	"nesbase/ppu.inc"
	.include	"nesbase/oam.inc"
	.include	"nesbase/irq.inc"
	.include	"nesbase/stack.inc"
	.include	"nesbase/vram.inc"

	.include	"nesbase/math.inc"
	.include	"nesbase/print.inc"
	.include	"nesbase/macro.inc"

	.include	"nesbase/mapper.inc"

;
; Hardware Config
;
	.include	"config.inc"  ; from project root.

	.ifndef	HW_MAPPER
	.error	"Mapper is undefined! Did you write config.inc?"
	.endif

	.include	"nesbase/mapper/uxrom.inc"
;	.include	"nesbase/mapper/mmc3.inc"

	.endif  ; NESBASE_NESBASE_INC
