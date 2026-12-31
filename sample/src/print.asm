	.include	"nesbase/famicom.inc"
	.include	"nesbase/ppu.inc"
	.include	"nesbase/vram.inc"
	.include	"nesbase/temp.inc"

	.export		print_string_t
	.export		print_string_t2

	.segment	"PRGFIXED"
; g_addr.w = null-terminated string address
; Return:
; A = length of string
strlen:
	ldy	#$00
	ldx	#$00
@strlentop:
	lda	(g_addr), y
	beq	@done
	; Skip additional bytes for Kana
	cmp	#$E3
	bne	:+
	iny
	iny
:
	inx
	iny
	bne	@strlentop  ; branch up; will abort if string is >= 256
@done:
	txa
	rts

; Use vram_t_set_ppu before calling this.
; g_addr.w = null-terminated UTF-8 string address
; g_addr2.w = PPU address
; Load g_addr.w with the string address.
print_string_t:
	; PPU address
	lda	g_addr2
	sta	g_vram_t_ptr
	lda	g_addr2+1
	sta	g_vram_t_ptr+1
print_string_t2:  ; variant that uses g_vram_t_ptr directly
	lda	#$00  ; horizontal
	jsr	vram_queue_set_ppu
	bcs	@finished
	; Data
	jsr	strlen  ; A := string len
	jsr	vram_queue_set_buffer
	bcs	@finished

	; Copy our tile data (string) to the buffer.
	ldy	#$00
@copytop:
	lda	(g_addr), y
	beq	@finished
	; Minimal UTF-8 Kana support.
	cmp	#$E3  ; start of hiragana or katakana.
	beq	@kana
	cmp	#$00
	bmi	@skip
	sec
	sbc	#' '
	tax
	lda	@ascii_lut, x
;	; Numbers
;	cmp	#'0'
;
	sta	(g_vram_t_ptr), y
@skip:
	iny
	bne	@copytop
@finished:
	rts
@kana:
	iny  ; advance past code page indication
	lda	(g_addr), y
;	tax  ; storage
;	and	#$3C
;	beq	:+
;	; we can only handle the first page with kana.
;	dey
;	bne	@kana_skip
;	beq	@kana_skip
;:
;	txa
	; first byte's two bits are taken and shifted up by six (rolled for speed)
	ror
	ror
	ror
	and	#$03<<6
	sta	g_temp
	; second byte is mostly used as is
	iny
	lda	(g_addr), y
	and	#$3F
	ora	g_temp  ; bring in the upper bits

	; We messed with Y, but the string function above assumes the string and
	; the VRAM buffer track together. Put Y back to how it was, and then move
	; the string pointer by two instead.

	; Y -= 2
	dey
	dey
	; Write the data
	sta	(g_vram_t_ptr), y
;	bne	@kana_skip
;
;@kana_proceed:
;	dey
;	dey
@kana_skip:
	; g_addr (string source) += 2
	lda	g_addr
	clc
	adc	#$02
	sta	g_addr
	lda	g_addr+1
	adc	#$00  ; leave the carry in from the LSB
	sta	g_addr+1

	bne	@copytop
	beq	@copytop

@ascii_lut:
; $20 -         ' '    !    "    #    $    %    &    '    (    )    *    +    ,    -    .    /
	.byte	$00, $F8, $97, $00, $98, $00, $00, $9D, $F0, $F1, $F9, $FA, $FE, $FD, $FF, $9E
; $30 -           0    1    2    3    4    5    6    7    8    9    :    ;    <    =    >    ?
	.byte	$12, $13, $14, $15, $16, $17, $18, $19, $1A, $1B, $9F, $00, $10, $06, $11, $07
; $40 -           @    A    B    C    D    E    F    G    H    I    J    K    L    M    N    O
	.byte	$00, $20, $21, $22, $23, $24, $25, $26, $27, $28, $29, $2A, $2B, $2C, $2D, $2E
; $50 -           P    Q    R    S    T    U    V    W    X    Y    Z    [    \    ]    ^    _
	.byte	$2F, $30, $31, $32, $33, $34, $35, $36, $37, $38, $39, $10, $00, $11, $FB, $08
; $60 -           `    a    b    c    d    e    f    g    h    i    j    k    l    m    n    o
	.byte	$01, $20, $21, $22, $23, $24, $25, $26, $27, $28, $29, $2A, $2B, $2C, $2D, $2E
; $70 -           p    q    r    s    t    u    v    w    x    y    z    {    |    }    ~  DEL
	.byte	$2F, $30, $31, $32, $33, $34, $35, $36, $37, $38, $39, $0C, $00, $0D, $1C, $00
