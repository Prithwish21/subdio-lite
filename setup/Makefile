# Makes the setup file, in build. Subdio Lite must be built first.
#
# NSIS must be on PATH, or give NSIS=...

SHELL := cmd.exe
CC := gcc
NSIS := makensis
LISTS := kernel32 user32 gdi32 msvcrt
FLAGS := -m32 -march=i586 -mtune=generic -Os -std=gnu17 -fno-math-errno -fno-builtin-sin -fno-builtin-cos -fno-asynchronous-unwind-tables -fno-ident -ffunction-sections -fdata-sections
WARN := -Wall -Wextra -Wno-missing-field-initializers -Wno-cast-function-type -Wno-unused-function -Wframe-larger-than=3800

.PHONY: all clean
all: build/window.dll
	"$(NSIS)" /V2 setup.nsi

build:
	mkdir build

build/window.dll: window.c ../paint.c $(LISTS:%=build/lib%.a)
	$(CC) $(FLAGS) $(WARN) -shared -nostdlib -nostartfiles -s -Wl,-e,_DllMain@12,--subsystem,windows:5.0,--gc-sections,--no-insert-timestamp -o $@ window.c -Lbuild $(LISTS:%=-l%)

# The functions of Windows it needs. The lists are shared with the program.
build/lib%.a: ../win/%.def | build
	dlltool -k -m i386 --as-flags=--32 --temp-prefix build/$* -d $< -l $@

clean:
	if exist build rmdir /s /q build
