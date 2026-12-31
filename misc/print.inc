

; g_addr.w = null-terminated UTF-8 string address
; g_addr2.w = PPU address
	.import	print_string_t
	.import	print_string_t2

.macro print_calcaddr argx, argy
	lda	#>(((argx)+((argy)*$20))+$2000)
	sta	g_vram_t_ptr
	lda	#<(((argx)+((argy)*$20))+$2000)
	sta	g_vram_t_ptr+1
.endmacro

.macro print straddr
	lda	#<(straddr)
	sta	g_addr
	lda	#>(straddr)
	sta	g_addr+1
	jsr	print_string_t2
.endmacro

.macro print_at argx, argy, straddr
	print_calcaddr argx, argy
	print straddr
.endmacro
