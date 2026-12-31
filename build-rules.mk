#
# Build Rules for local tools, toolchain, and 2A03 code.
#

# Toolchain and tools.
$(CC65):
	$(MKDIR) -p $(TOOLCHAIN)
	-git clone https://github.com/cc65/cc65 $(TOOLCHAIN)
	cd $(TOOLCHAIN) && git reset --hard 4ceb10ef988298f4011d6d9039ff061bd65b60d1
	$(MAKE) -j$(nproc) -C $(TOOLCHAIN)

clean_tools:
	$(MAKE) -C $(TOOLCHAIN) clean

# Project Sources.
$(OUTDIR)/$(ROMNAME): $(OBJECTS_ASM) $(OBJECTS_C) $(CC65)
	$(MKDIR) -p $(@D)
	@$(BASH) -c 'printf "\t\e[94m[ LNK ]\e[0m $(OBJECTS_ASM) $(OBJECTS_C)\n"'
	$(LD65) -o $@ $(LDFLAGS) $(OBJECTS_ASM) $(OBJECTS_C)

$(OBJDIR)/%.o: %.asm $(CC65) prebuild
	@$(BASH) -c 'printf "\t\e[96m[ ASM ]\e[0m $<\n"'
	@$(MKDIR) -p $(OBJDIR)/$(<D)
	$(CA65) $(ASFLAGS) $< -o $@

$(OBJDIR)/%.o: %.c $(CC65) prebuild
	@$(BASH) -c 'printf "\t\e[96m[  C  ]\e[0m $<\n"'
	@$(MKDIR) -p $(OBJDIR)/$(<D)
	$(CC65) $(CFLAGS) $< -o $@

# Test targets.
test: $(OUTDIR)/$(ROMNAME)
	$(EMULATOR) $<

upload: $(OUTDIR)/$(ROMNAME)
	# Ugly hack to avoid big terminfo file that breaks edn8usb
	TERM=0 $(EDN8USB) $<
