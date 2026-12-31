# UOROM (64K)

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
	PRG3:      start = $C000, size = $4000, type = ro, file = %O, fill=yes, fillval=$03;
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

	PRGFIXED:  load = PRG3, type = ro, start = $C000;
	VECTORS:   load = PRG3, type = ro, start = $FFFA;
}
