#!/bin/sh
# Builds a test game against the source tree's adv3 with the German module.
# Usage: build.sh <game> [language]   (game without .t; language defaults to de_de)
T=C:/Projects/tads-runner
B=${TADS_BIN:-$T/build/default/tads3}
G=${1:-test}
L=${2:-de_de}
mkdir -p obj_$L
$B/t3make.exe -Fy obj_$L -Fo obj_$L -a -FI $T/tads3/include -FL $T/tads3/lib \
  -I $T/tads3/lib/adv3 -I $T/tads3/lib/adv3/$L -D LANGUAGE=$L -D MESSAGESTYLE=neu \
  -o $G.t3 -lib system -lib adv3/adv3 $G.t 2>&1 | grep -v "^	\(symbol_export\|compile\|link\|preinit\)\|Memory blocks\|Total blocks\|^$\|TADS Compiler"
