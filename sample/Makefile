# Project Config

PROJECT_NAME = nesbase-sample
NESBASE := ..
EMULATOR := ~/bin/mesen
LDSCRIPT := $(NESBASE)/ldscripts/nrom.ld

include $(NESBASE)/env.mk

SOURCES_C   := $(shell find $(SRCDIR)/ -name '*.c' -print)
SOURCES_ASM := $(shell find $(SRCDIR)/ -name '*.asm' -print)

include $(NESBASE)/sources.mk

OBJECTS_C   := $(addprefix $(OBJDIR)/, $(SOURCES_C:.c=.o))
OBJECTS_ASM := $(addprefix $(OBJDIR)/, $(SOURCES_ASM:.asm=.o))

# Recipes

.PHONY: all clean clean_all

all: $(OUTDIR)/$(ROMNAME)
.DEFAULT_GOAL = all

clean: clean_assets
	rm -rfv $(OUTDIR)
	rm -rfv $(WRKDIR)

include assets.mk

include $(NESBASE)/build-rules.mk
