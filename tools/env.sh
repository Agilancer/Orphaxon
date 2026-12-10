# What the other scripts here share. Set GODOT to the console build of Godot 4.7.2 if it is not where this looks for it.
cd "$(dirname "${BASH_SOURCE[0]}")/.." || exit 1
GODOT="${GODOT:-C:/Godot/Godot_v4.7.2-stable_win64_console.exe}"
[ -x "$GODOT" ] || command -v "$GODOT" > /dev/null || { echo "Godot is not at $GODOT: set GODOT to it"; exit 1; }
mkdir -p build                  # out of git, and out of Godot's sight
touch build/.gdignore
