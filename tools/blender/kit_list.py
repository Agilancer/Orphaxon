# Writes the lists of pieces and enemies in assets/kit/README.md (between its two "list" marks) from the .json beside every
# sheet. Run it after kit.py or kit_enemies.py has made something anew:
#   python tools/blender/kit_list.py

import glob
import json
import os
import sys

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from kit_pieces import SHEETS  # noqa: E402

KIT = os.path.join(os.path.dirname(os.path.dirname(HERE)), "assets", "kit")
BEGIN, END = "<!-- list: made by tools/blender/kit_list.py -->", "<!-- end of list -->"


def size(d):
    return " × ".join("%.1f" % v if v >= 0.95 else "%.2f" % v for v in d["size"])


def main():
    out, pieces, tris = [], 0, 0
    for key in SHEETS:
        path = os.path.join(KIT, key, key + ".json")
        if not os.path.exists(path):
            print("not made yet:", key)
            continue
        with open(path, encoding="utf-8") as f:
            made = json.load(f)
        out += ["### %s" % key, "", "| Piece | Wide × high × deep, m | Rests on | Triangles |", "|---|---|---|---|"]
        out += ["| `%s` | %s | %s | %s |" % (n, size(d), d["base"], format(d["triangles"], ",")) for n, d in made.items()]
        out.append("")
        pieces += len(made)
        tris += sum(d["triangles"] for d in made.values())
    head = ["%d pieces on %d sheets, %s triangles in all." % (pieces, sum(1 for x in out if x.startswith("###")), format(tris, ",")), ""]
    foes = ["### enemies", "", "| Enemy | Wide × high × deep, m | Bones | Triangles | Moves (seconds; ↻ goes round) | Its walk's speed, m/s |",
            "|---|---|---|---|---|---|"]
    for path in sorted(glob.glob(os.path.join(KIT, "enemies", "*", "*.json"))):
        with open(path, encoding="utf-8") as f:
            (name, d), = json.load(f).items()
        moves = ", ".join("`%s` %.1f%s" % (m, t, " ↻" if m in d["loops"] else "") for m, t in sorted(d["moves"].items()))
        foes.append("| `%s` | %s | %d | %s | %s | %s |" % (name, size(d), d["bones"], format(d["triangles"], ","), moves or "none: move its bones",
                                                          d["speed"].get("walk", "")))
    readme = os.path.join(KIT, "README.md")
    with open(readme, encoding="utf-8") as f:
        s = f.read()
    a, b = s.index(BEGIN) + len(BEGIN), s.index(END)
    with open(readme, "w", encoding="utf-8", newline="\n") as f:
        f.write(s[:a] + "\n\n" + "\n".join(head + foes + [""] + out) + "\n" + s[b:])
    print(head[0])


if __name__ == "__main__":
    main()
