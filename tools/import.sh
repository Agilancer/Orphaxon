#!/bin/bash
# Imports what is new in assets/ (the first time, everything: several minutes, for the 8K pictures).
. "$(dirname "$0")/env.sh"
"$GODOT" --headless --path . --import > build/import.log 2>&1
grep -E "SCRIPT ERROR|Parse Error|ERROR: .*gd|   at: .*gd" build/import.log | head -40
# the importer rewrites this one file's line ends and nothing else in it: put them back, so that git sees no change
git diff --quiet --ignore-cr-at-eol -- assets/hero 2> /dev/null && git checkout -q -- assets/hero/*.import 2> /dev/null; true
