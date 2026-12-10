#!/bin/bash
# Photographs rooms into build/looks/<time>:  bash tools/look.sh four,road [--gear=boots,three] [--beam=1] [--dead=borer] [--fps]
# The rooms' names are those of levels/; where he stands in each is in tools/rooms_look.gd (PLACES), or say four:20:4.
. "$(dirname "$0")/env.sh"
OUT=build/looks/$(date +%Y%m%d_%H%M%S); mkdir -p $OUT
timeout 500 "$GODOT" --path . --resolution 1600x900 --script res://tools/rooms_look.gd -- --out=$OUT --only=$1 "${@:2}" > $OUT/log.txt 2>&1
grep -E "SCRIPT ERROR|res://|built in|brought in|fps" $OUT/log.txt | head -40
ls $OUT/*.png
