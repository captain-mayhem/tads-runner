#!/bin/sh
# Runs a test game with commands from a file (or stdin) and prints the
# transcript in UTF-8 without carriage returns.
# Usage: run.sh <game.t3> [commands.txt]
B=${TADS_BIN:-C:/Projects/tads-runner/build/default/tads3}
G=${1:-test.t3}
if [ -n "$2" ]; then exec < "$2"; fi
$B/t3run.exe -plain -cs utf-8 "$G" 2>&1 \
  | tr -d '\r' | grep -v "Memory blocks still in use\|Total blocks in use"
