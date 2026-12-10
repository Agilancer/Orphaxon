"""Draws every room and writes levels/*.txt. The rooms are described in upper.py (the surface and the line) and lower.py
(Level Four). Edit those, never the .txt files, and run this again:  python tools/levels/build.py

M(w, h, c)            a map of w by h tiles of one metre, filled with c ("#" wall, "%" rock, "." air, "-" a gallery)
  .box(x0,y0,x1,y1,c) sets a rectangle; metres, y up, the upper ends not included
  .deck(x0,x1,y)      a gallery whose top is at y: he jumps up through it, and lets himself down with down + jump
write(name, m, head, body)   writes the room. HANDOFF.md, "The rooms", says what the lines in head and body mean.
"""
import os

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "..", "..", "levels")


class M:
    def __init__(s, w, h, c="#"):
        s.w, s.h = w, h
        s.g = [[c] * w for _ in range(h)]

    def box(s, x0, y0, x1, y1, c="."):
        for y in range(y0, y1):
            for x in range(x0, x1):
                if 0 <= x < s.w and 0 <= y < s.h:
                    s.g[s.h - 1 - y][x] = c
        return s

    def deck(s, x0, x1, y):
        return s.box(x0, y - 1, x1, y, "-")

    def text(s):
        return "\n".join("".join(r) for r in s.g)


def write(name, m, head, body):
    with open(os.path.join(OUT, name + ".txt"), "w", encoding="utf-8", newline="\n") as f:
        f.write(head.strip() + "\n\nmap\n" + m.text() + "\nend\n\n" + body.strip() + "\n")
    print(name, m.w, m.h)


for part in ("upper.py", "lower.py"):
    with open(os.path.join(HERE, part), encoding="utf-8") as f:
        exec(compile(f.read(), part, "exec"))
