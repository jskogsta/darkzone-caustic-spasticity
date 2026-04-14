#!/bin/bash
# Build Caustic Spasticity using KickAssembler 5.x
# https://theweb.dk/KickAssembler/
#
# Usage:
#   ./build.sh                              # uses KickAss.jar in current dir
#   KICKASS=/path/to/KickAss.jar ./build.sh # explicit path

KICKASS="${KICKASS:-KickAss.jar}"
java -jar "$KICKASS" craptro-dz-v1.5.asm
