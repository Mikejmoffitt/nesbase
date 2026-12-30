
	.if	HW_MAPPER = MAPPER_UXROM

	.import	uxrom_bank_tbl

; Static bankswitch
.macro	uxrom_bank_static bankno
:
	lda	#bankno
	sta	1+:-  ; writes over constant in ROM for bus conflicts
.endmacro

; Dynamic bankswitch (bank in A); trashes Y
.macro uxrom_bank
	tay
	sta	uxrom_bank_tbl, y
.endmacro

	.endif  ; HW_MAPPER
