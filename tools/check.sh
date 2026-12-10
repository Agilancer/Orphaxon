#!/bin/bash
# Parses scripts and prints only what is wrong:  bash tools/check.sh [scripts/world.gd ...]
. "$(dirname "$0")/env.sh"
for f in ${@:-scripts/*.gd tools/*.gd}; do
	timeout 60 "$GODOT" --headless --path . --check-only --script res://$f 2>&1 | grep -A1 "Parse Error\|SCRIPT ERROR"
done; true
