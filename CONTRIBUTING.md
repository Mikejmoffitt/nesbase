# Overview

Additions and improvements are allowed and welcome. Please be considerate of my requests below and take care before submitting changes.

# Generate AI (LLM) Policy

Use of *GenAI assistants, 'agents', or outright generated code is unwanted.* This section is not about to be a long philosophical nor technical discussion, and I am not welcoming discussion on this topic. I am only interested in contributions you wrote and considered yourself. If you're using such tools and hide it when submitting a PR, well, shame on you for intentionally skirting a clearly written rule. It's not my job to police every single thing that falls under my nose, but I would like to request some decency in the form of respecting my wishes, especially if you intend to use anything I've put up for free use like this.

If you would like help understanding a structural decision or want feedback on how to best integrate a new change, please reach out directly to me or another contributor!

# Structure

I don't go over every file's role, but rather will lay out what the motivation is behind the file structure in place.

Nesbase is built as source alongside an application, rather than being linked to. The reason for this is that it was born from me slicing off some support code I wrote for a test project, and this was the simplest thing to do. The application Makefile gets the basic nesbase environment variables, sources, and build rules from `.mk` files in `nesbase/`.

Linker scripts are provided in `nesbase/ldscripts` and may be referenced by the project Makefile, but nothing stops the user from copying one out and making their own variant and using that instead. The project is expected to have `config.inc` in the root, which is used to specify the mapper and ROM sizes. This is used for conditional assembly in nesbase itself, as well as assembly of the iNES header.

In general, `nesbase/src/nesbase` is where nesbase library components and macros live, and `nesbase.inc` should expose everything the application developer needs to work with it. Supporting this, `nesbase.inc` includes all the `.inc` files that expose variables, functions, and other symbols, so the application developer need not manually use `.import` for these.

# Code Style
All of nesbase is written in 6502 assembly language, so please resist making assumptions based on experience with other languages. Generally speaking, look around the codebase and get a grip on how I write, and try to write code that "fits in".

Columns are maintained with tab characters, while formatting within a block is done with spaces. As a result of this, I don't care if your tab width is 4, 8, or anything else (note: a tab width < 4 will be messy for assembly). If you find a spot where tabs are employed _for formatting_ by mistake, a change to move them to spaces will be appreciated.

All mnemonics are lowercase, as are macros that create code (as we can see macros as psuedo-instructions). Variables are prefixed with `g_` for *global* symbols (exposed via `.export`) or `_s` for *static* symbols (used only within the translation unit). Variables generally live in the `BSS` or `ZEROPAGE` segment.

Function names are `snake_case`. Struct names are `CamelCase`, though this is a matter of theory as 6502 lends itself to striped arrays rather than structs, per se; accordingly, no structs are in use at the time of writing.

When calling functions, especially in other translation units, make no assumptions about register preservation unless documentation explictly describes it. This is true, too, of ZP temporary variables (see `nesbase/src/temp.asm`).

Try not to create unnecessary `@local_labels` for little jumps and loops, where an anonymous label (`:`) will suffice. That said, if the flow is difficult to track, a named local is a good thing. Please do not introduce extra indentation levels to indicate flow depth within a function.

When there is an `.endif`, please annotate it with an indication of what it terminates. For example, if a block opens with `.if HW_MAPPER = MAPPER_NROM`, I expect to see `.endif  ; HW_MAPPER` at the other end.

Macro arguments should wrap the arguments in `(parens)` when using them.

# Tiny Contributions

A one-line contribution that provides a dubious speed improvement and does nothing else will be mildly annoying. If it improved the hot loop of the VRAM queue, there's value there, but shaving off one cycle in the initial reset code is of little benefit and smells a little like a haughty path towards contribution credit. In general build some rapport or integrate it into something else.

I understand that this request seems petty and self-aggrandizing, but I've received requests like this in the past from people who didn't appear to even use the library, and it rubbed me the wrong way.

# Other

Please reach out if you have questions, criticisms, or anything else to say.

