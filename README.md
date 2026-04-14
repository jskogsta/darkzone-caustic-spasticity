# Caustic Spasticity — DarkZone / Syntax 2019

C64 intro released by [DarkZone](https://darkzone.no/) at [Syntax 2019](https://www.syntaxparty.org/) in Melbourne, Australia.

![Screenshot](screenshot.jpg)

- **Release on CSDB:** https://csdb.dk/release/?id=183435
- **Run in browser:** https://jorgen.skogstad.com/8-16bit/caustic-spasticity/
- **Download PRG:** [`release/craptro-dz-v1.5.prg`](release/craptro-dz-v1.5.prg)

## About

A C64 intro written in 6502 assembly. Features a rotating DarkZone logo using a bitmap/koala graphics approach, raster interrupt effects, and a SID tune (Active Intro 14 by Active).

Code by Agnostic (TerraCom). Logo artwork by Intrinsic.

## Repository layout

```
craptro-dz-v1.5.asm         Main entry point — assemble this file
code/                        Source modules (imported by main file)
macros/macros.asm            KickAssembler macro library
bitmaps/                     C64 graphics data (.bin/.raw/.koala/.fli) + source PNGs
resources/                   SID tune (.sid) and custom font (.ctm)
build.sh                     Build script
```

## Building

Requires [KickAssembler 5.x](https://theweb.dk/KickAssembler/) and Java 8+.

```bash
# With KickAss.jar in the current directory:
./build.sh

# Or point to your local KickAss.jar:
KICKASS=/path/to/KickAss.jar ./build.sh
```

Output: `craptro-dz-v1.5.prg` — load into VICE or any C64 emulator.

## Tools used

- [KickAssembler](https://theweb.dk/KickAssembler/) — 6502 assembler
- [Exomizer](https://bitbucket.org/magli143/exomizer/wiki/Home) — binary cruncher (for the released `.prg`)
- [VICE](https://vice-emu.sourceforge.io/) — C64 emulator for testing
- [Multipaint](http://multipaint.kameli.net/) / [TRSE](https://lemonspawn.com/turbo-rascal-syntax-error-expected-but-begin/) — graphics conversion

## Group

[DarkZone](https://darkzone.no/) is a Norwegian demogroup founded in 1992.
