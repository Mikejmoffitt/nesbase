#
# NESBase Sources and Flags
#

NESBASE_SRCDIR := $(NESBASE)/src

SOURCES_C   += $(shell find $(NESBASE_SRCDIR)/ -name '*.c' -print)
SOURCES_ASM += $(shell find $(NESBASE_SRCDIR)/ -name '*.asm' -print)

ASFLAGS += -I $(NESBASE_SRCDIR)
CCFLAGS += -I $(NESBASE_SRCDIR)

