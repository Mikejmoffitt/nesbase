; Support for UXROM banking without bus conflicts. A table is provided that
; allows you to write to the ROM without conflict, in the case that a bank
; number is not an immediate value in ROM. (For the immediate case, just use
; the macro in macros/uxrom.inc).
	.include	"config.inc"
	.include	"nesbase/mapper.inc"

	.if	HW_MAPPER = MAPPER_UXROM

	.segment	"PRGFIXED"

	.export	uxrom_bank_tbl

; Banks in the number specified in a.
; Table for UxROM bankswitching without bus conflicts.
uxrom_bank_tbl:
	.byte	0, 1, 2, 3, 4, 5, 6, 7
	.byte	8, 9, 10, 11, 12, 13, 14, 15

	.endif  ; HW_MAPPER
