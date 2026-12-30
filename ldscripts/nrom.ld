# NROM32

MEMORY
{
	# RAM
	ZEROPAGE:  start = $0000, size = $0100, file = "";
	STACK:     start = $0100, size = $0100, file = "";
	OAM:       start = $0200, size = $0100, file = "";
	RAM:       start = $0300, size = $0500, file = "";

	# Program ROM
	HEADER:    start = $0000, size = $0010, fill = yes, fillval=$FF;
	PRG:       start = $8000, size = $8000, file = %O, type = ro, fill=yes, fillval=$FF;

	# Character ROM
	CHR:       start = $0000, size = $2000, file = %O, type = ro, fill=yes, fillval=$FF;
}

SEGMENTS
{
	HEADER:    load = HEADER, type = ro;

	ZEROPAGE:  load = ZEROPAGE, type = zp;
	STACK:     load = STACK, type = bss, align = $100;
	OAM_LIST:  load = OAM, type = bss, align = $100;
	BSS:       load = RAM, type = bss, align = $100, optional = yes;

	# PRG Banks
	PRGFIXED:  load = PRG, type = ro, start = $8000;
	VECTORS:   load = PRG, type = ro, start = $FFFA;

	# CHR banks
	CHR:       load = CHR, type = ro, start = $0000, optional = yes;
}
