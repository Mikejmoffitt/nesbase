# -----------------------------------------------------------------------------
#
# NESBase
#
# Paths and tools
#
# -----------------------------------------------------------------------------

NESBASE ?= nesbase
BASH ?= bash
MKDIR ?= mkdir
MAKE ?= make

TOOLS_DIR := $(NESBASE)/tools
TOOLCHAIN := $(TOOLS_DIR)/cc65

# The CA65 toolchain.
AR65     := $(TOOLCHAIN)/bin/ar65
CA65     := $(TOOLCHAIN)/bin/ca65
CC65     := $(TOOLCHAIN)/bin/cc65
CHRCVT65 := $(TOOLCHAIN)/bin/chrcvt65
CL65     := $(TOOLCHAIN)/bin/cl65
CO65     := $(TOOLCHAIN)/bin/co65
DA65     := $(TOOLCHAIN)/bin/da65
GRC65    := $(TOOLCHAIN)/bin/grc65
LD65     := $(TOOLCHAIN)/bin/ld65
OD65     := $(TOOLCHAIN)/bin/od65
SIM65    := $(TOOLCHAIN)/bin/sim65
SP65     := $(TOOLCHAIN)/bin/sp65

# Other tools.
EDN8USB := $(TOOLS_DIR)/edn8usb

# Paths and files.
SRCDIR     ?= src
WRKDIR     ?= wrk
OUTDIR     ?= out
OBJDIR     := $(WRKDIR)/obj
MAPNAME    ?= map.txt
LABELSNAME ?= labels.txt
LISTNAME   ?= listing.txt
ROMNAME    := $(PROJECT_NAME).nes
DBGNAME    := $(PROJECT_NAME).dbg

# Toolchain configuration.
ASFLAGS := -I . \
           -I $(SRCDIR) \
           -g \
           --color on \
           -U

CCFLAGS := -I . \
           -I $(SRCDIR) \
           -Cl \
           -O \
           -Or \

LDFLAGS := -C $(LDSCRIPT) \
           -m $(OUTDIR)/$(MAPNAME) \
           -Ln $(OUTDIR)/$(LABELSNAME) \
           --dbgfile $(OUTDIR)/$(DBGNAME)
