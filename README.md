# nesbase

This is some simple NES / Famicom base system code I have used and improved upon between some private projects of mine. I have factored out the code and large parts of the build system into this repository so I may use it as a submodule now and in the future.

I would be happy if you can make use of this as a template or part of your own project, especially so if you would like to help improve it.

The code and files contained here are licensed under the MIT License; please see `LICENSE` for more detail.

# getting started

Assuming you have a git repo for your application, you can integrate nesbase like so:

```
git submodule add git@github.com:mikejmoffitt/nesbase
cp -r nesbase/sample/* .
```

In the `Makefile` change the NESBASE definition line to something like

```
NESBASE := nesbase
```

At this point you should be able to build the project with `make` and run it with `make test`.

# functionality

I've tried to cover a lot of the basic functionality needed to make a NES game, though a lot of high-level functionality is left as an exercise to the writer.

## build system
The project-specific `Makefile` references some build rules and sources lists within `nesbase/` and accordingly is very short. There is room for the developer to create a `prebuild` target that is run before any code translation, so managing asset conversion/processing can be part of the whole build process too. The code for nesbase and the application are separate, and easily kept independently up to date due to this.

### project template
`nesbase/template` contains a sample project that can be copied and modified as seen fit.
The user is not locked in to my linker scripts, though the ones in `nesbase/ldscripts` may be used as-is if they are appropriate.

## joypad
Player 1 and 2 joypads are polled right before the start of a new frame. The current state, as well as positive edge presses, are stored in striped arrays. The code is DPCM-safe, in that it reads twice and will re-read the state until an agreement is met.

## ppu
Basic init code is present, as well as storage for nominal `PPUMASK`/`PPUCTRL` data. When disabling rendering writing $00 to `PPUMASK` is a very common practice; at the end of vblank nesbase will restore `g_ppumask` to `PPUMASK`. If you really wanted the screen off, it'd be prudent to clear `g_ppumask` and let that take effect in the next frame.

Otherwise there are a number of helpful PPU macros, and the register bits have been broken out into semantically legible symbols.

### palette
A 32-byte buffer is present at `g_pal` and `g_pal_dirty` is used to mark it ready for transfer (bit 0 = BG, bit 1 = sprites). Macros in `ppu.inc` make it very easy to just load up a palette line for either sprites or backgrounds.

## sys

### startup
The startup code lives in `sys.asm`, in the fixed PRG bank. WRAM and VRAM are cleared and the various management structures are initialized. At the end is a jump to main with interrupts turned on.

### interrupt handling
From a background in embedded software engineering I have the instinct of trying to avoid doing anything in an interrupt context when possible. As a result, the NMI (vblank) handler is very short - it disables NMI, clears the vbl wait flag, and exits. It's expected that the user calls `nb_finish` at the end of a frame, and "NMI things" are done within `nb_finish` (VRAM queue transfers, sprite OAM, base scroll updates, joypad poll) with user operations done afterwards. If this is found to be too restrictive I will hook up a function pointer that can be registered for NMI use.

In contrast the IRQ vector is the responsibility of the application developer; `v_irq` is imported in `sys.asm` but must be provided by the user. If it is not needed a simple `rti` will suffice, but this way none of my code gets in the way of mapper-specific IRQ handling or frame counter tricks or whatever. A function variable and set macros are provided, but the actual hookup within `v_isr` is up to the application developer.

## mapper support
Bankswitching functions and macros are present for the mappers supported by nesbase. MMC3 is only in a rudimentary state, but UxROM is good to go for bus-conflict-free changes, either static or dynamic.

## spr
Sprite list init, termination, and index management is taken care of. A simple metasprite format has also been defined and drawing functions exist for it, but its use is entirely optional.

## vram
A simple 256-byte VRAM command queue has been provided. It can set the PPU address, repeat a single byte, or copy a string of data (32 bytes max per transfer). This allows the application code to be structured such that basic drawing is not done synchronously with the application logic. Most NES games will end up doing something like this, or having parallel code for "during vdisp" and "during nmi" sections.

## temp
Storage for some zero-page temporary variables (e.g. `temp` or `addr`) are provided. The contents should not be considered precious within these variables, as both application code and nesbase code will use these.

## header
The header is assembled in a special segment, using information defined in `config.inc` (part of the project that must be present).

# misc utils

I've got some extra utility code that might be useful, but shouldn't be considered "core" to nesbase. It lives in `nesbase/misc` and can be copied into a project as you see fit.

## print
A rudimentary UTF-8 printer which make use of the VRAM command queue, at least as far as supporting regular alphanumerics and basic kana.

# todo

These parts need improvement.

## fade

Palettes work but I don't have any fade code yet.

## mmc3

I can bring this in from an old project but I am still cleaning it up a bit.

## edn8usb C port
I want to rewrite the everdrive USB utility in plain C and get it working easily on any OS. The current C# tool barely builds due to some janky limit of the `msc` compiler, where a large `terminfo` database causes it to neither compile, nor allow the compiled `edn8usb` to run due to the same issue being present in the runtime. I have a workaround to get it running by setting `TERM=0` but I don't want to bring in `mono-devel` nor that janky hack as a build rule.

## multilingual docs
I want to get Japanese, Spanish, French, and any other number of languages in there for the usage guide. The guide itself still has to be fleshed out.

I am not interested in a machine translation! If I wanted that I'd do it myself. The thing holding this back is that I'd like to wait until the project is a little more mature so there won't be so much maintenance between the versions.
