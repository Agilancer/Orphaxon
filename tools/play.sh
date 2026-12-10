#!/bin/bash
# Plays the game by pressing its buttons:  bash tools/play.sh [--from=road] [--to=store]   (no two at once, and nothing else on the screen)
# Prints what passed and failed; pictures and the whole log go to build/plays/<time>. All of it takes about twenty minutes.
. "$(dirname "$0")/env.sh"
OUT=build/plays/$(date +%Y%m%d_%H%M%S); mkdir -p $OUT; echo $OUT
"$GODOT" --path . --resolution 1600x900 --script res://tools/rooms_test.gd -- --out=$OUT "$@" > $OUT/log.txt 2>&1
grep -E "^(PASS|FAIL|--|ROOMS|stands)|SCRIPT ERROR|res://" $OUT/log.txt
