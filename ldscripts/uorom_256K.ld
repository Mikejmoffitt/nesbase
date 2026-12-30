# UOROM (256K)

MEMORY
{
	# RAM
	ZEROPAGE:  start = $0000, size = $0100, file = "";
	STACK:     start = $0100, size = $0100, file = "";
	OAM:       start = $0200, size = $0100, file = "";
	RAM:       start = $0300, size = $0500, file = "";

	# Program ROM
	HEADER:    start = $0000, size = $0010, fill = yes, fillval=$FF;
	PRG0:      start = $8000, size = $4000, type = ro, file = %O, fill=yes, fillval=$00;
	PRG1:      start = $8000, size = $4000, type = ro, file = %O, fill=yes, fillval=$01;
	PRG2:      start = $8000, size = $4000, type = ro, file = %O, fill=yes, fillval=$02;
	PRG3:      start = $8000, size = $4000, type = ro, file = %O, fill=yes, fillval=$03;
	PRG4:      start = $8000, size = $4000, type = ro, file = %O, fill=yes, fillval=$04;
	PRG5:      start = $8000, size = $4000, type = ro, file = %O, fill=yes, fillval=$05;
	PRG6:      start = $8000, size = $4000, type = ro, file = %O, fill=yes, fillval=$06;
	PRG7:      start = $8000, size = $4000, type = ro, file = %O, fill=yes, fillval=$07;
	PRG8:      start = $8000, size = $4000, type = ro, file = %O, fill=yes, fillval=$08;
	PRG9:      start = $8000, size = $4000, type = ro, file = %O, fill=yes, fillval=$09;
	PRGA:      start = $8000, size = $4000, type = ro, file = %O, fill=yes, fillval=$0A;
	PRGB:      start = $8000, size = $4000, type = ro, file = %O, fill=yes, fillval=$0B;
	PRGC:      start = $8000, size = $4000, type = ro, file = %O, fill=yes, fillval=$0C;
	PRGD:      start = $8000, size = $4000, type = ro, file = %O, fill=yes, fillval=$0D;
	PRGE:      start = $8000, size = $4000, type = ro, file = %O, fill=yes, fillval=$0E;
	PRGF:      start = $C000, size = $4000, type = ro, file = %O, fill=yes, fillval=$0F;
}

SEGMENTS
{
	HEADER:    load = HEADER;

	ZEROPAGE:  load = ZEROPAGE, type=zp;
	STACK:     load = STACK, type = bss, align = $100;
	OAM_LIST:  load = OAM, type = bss, align = $100;
	BSS:       load = RAM, type = bss, align = $100, optional = yes;

	BANK0:     load = PRG0,  type = ro, align = $100, optional = yes;
	BANK1:     load = PRG1,  type = ro, align = $100, optional = yes;
	BANK2:     load = PRG2,  type = ro, align = $100, optional = yes;
	BANK3:     load = PRG3,  type = ro, align = $100, optional = yes;
	BANK4:     load = PRG4,  type = ro, align = $100, optional = yes;
	BANK5:     load = PRG5,  type = ro, align = $100, optional = yes;
	BANK6:     load = PRG6,  type = ro, align = $100, optional = yes;
	BANK7:     load = PRG7,  type = ro, align = $100, optional = yes;
	BANK8:     load = PRG8,  type = ro, align = $100, optional = yes;
	BANK9:     load = PRG9,  type = ro, align = $100, optional = yes;
	BANKA:     load = PRGA,  type = ro, align = $100, optional = yes;
	BANKB:     load = PRGB,  type = ro, align = $100, optional = yes;
	BANKC:     load = PRGC,  type = ro, align = $100, optional = yes;
	BANKD:     load = PRGD,  type = ro, align = $100, optional = yes;
	BANKE:     load = PRGE,  type = ro, align = $100, optional = yes;

	PRGFIXED:  load = PRGF, type = ro, start = $C000;
	VECTORS:   load = PRGF, type = ro, start = $FFFA;
}
