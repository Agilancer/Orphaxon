"""Paints the signs of the base: the line's stencilled numbers, Hruska's rules on the wall, what is written on doors.

    python tools/paint_signs.py [name ...]

Every letter is a few strokes of its own (STROKES, below), laid down with a brush, a stencil or a grease pencil and then
worn, so nothing here is a font. The words come from story/script.md. Pictures go to assets/paint/, 8192 across, white
paint on nothing: the game colours them and lays them on floors and walls (scripts/paint.gd)."""
import math, os, random, re, sys
from PIL import Image, ImageChops, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "assets", "paint")
W = 8192
# a letter is strokes on a grid 4 wide and 6 high, y down; "c" strokes are smoothed into curves
STROKES = {
 "A": ["0,6 2,0 4,6", "0.8,4 3.2,4"], "B": ["0,6 0,0", "c0,0 2.6,0 3.4,1.4 2.6,2.8 0,2.8", "c0,2.8 3,2.8 4,4.4 3,6 0,6"],
 "C": ["c3.8,1.1 2.4,-0.1 0.5,0.9 0,3 0.5,5.1 2.4,6.1 3.8,4.9"], "D": ["0,6 0,0", "c0,0 2.4,0 4,1.5 4,4.5 2.4,6 0,6"],
 "E": ["3.6,0 0,0 0,6 3.6,6", "0,2.9 2.9,2.9"], "F": ["3.6,0 0,0 0,6", "0,2.9 2.8,2.9"],
 "G": ["c3.8,1 2.4,-0.1 0.5,0.9 0,3 0.5,5.1 2.4,6.1 3.9,5.2 3.9,3.3", "2.3,3.3 3.9,3.3"], "H": ["0,0 0,6", "4,0 4,6", "0,3 4,3"],
 "I": ["2,0 2,6"], "J": ["c3.4,0 3.4,4 3,5.6 1.6,6.1 0.3,5.3 0.1,4.3"], "K": ["0,0 0,6", "3.8,0 0,3.6", "1.2,2.6 4,6"],
 "L": ["0,0 0,6 3.6,6"], "M": ["0,6 0.2,0 2,3.8 3.8,0 4,6"], "N": ["0,6 0,0 4,6 4,0"],
 "O": ["c2,0 0.4,0.8 0,3 0.4,5.2 2,6 3.6,5.2 4,3 3.6,0.8 2,0"], "P": ["0,6 0,0", "c0,0 2.8,0 4,1.6 2.8,3.3 0,3.3"],
 "Q": ["c2,0 0.4,0.8 0,3 0.4,5.2 2,6 3.6,5.2 4,3 3.6,0.8 2,0", "2.5,4.4 4.2,6.4"],
 "R": ["0,6 0,0", "c0,0 2.8,0 3.8,1.5 2.8,3.1 0,3.1", "1.7,3.1 4,6"],
 "S": ["c3.6,0.9 2.2,-0.1 0.5,0.5 0.3,1.8 1.6,2.8 3,3.4 3.8,4.6 3,5.8 1.4,6.1 0.1,5.1"], "T": ["0,0 4,0", "2,0 2,6"],
 "U": ["c0,0 0,4 0.6,5.6 2,6.1 3.4,5.6 4,4 4,0"], "V": ["0,0 2,6 4,0"], "W": ["0,0 0.9,6 2,2.2 3.1,6 4,0"],
 "X": ["0,0 4,6", "4,0 0,6"], "Y": ["0,0 2,3 4,0", "2,3 2,6"], "Z": ["0,0 4,0 0,6 4,6"],
 "0": ["c2,0 0.5,0.8 0.1,3 0.5,5.2 2,6 3.5,5.2 3.9,3 3.5,0.8 2,0"], "1": ["0.8,1.2 2.2,0 2.2,6"],
 "2": ["c0.2,1.5 0.8,0.2 2.2,-0.1 3.6,0.7 3.6,2 2.6,3.4 0.1,6", "0.1,6 3.9,6"],
 "3": ["c0.2,0.8 1.8,-0.1 3.4,0.5 3.4,2 1.4,2.8", "c1.4,2.8 3.4,3 3.9,4.4 3,5.8 1.6,6.1 0.1,5.2"],
 "4": ["3,6 3,0 0,4.2 4,4.2"], "5": ["3.6,0 0.6,0 0.3,2.7", "c0.3,2.7 2,2.1 3.7,3 3.7,5 2.2,6.1 0.1,5.4"],
 "6": ["c3.4,0.3 1.6,0.6 0.3,2.6 0.2,4.6 1.2,6 2.9,5.9 3.8,4.6 3.2,3.1 1.6,2.9 0.3,4"], "7": ["0.1,0 3.9,0 1.4,6"],
 "8": ["c2,2.8 0.4,2 0.5,0.6 2,0 3.5,0.6 3.6,2 2,2.8 0.2,3.8 0.2,5.2 2,6.1 3.8,5.2 3.8,3.8 2,2.8"],
 "9": ["c3.7,2 2.4,3.1 0.8,2.9 0.2,1.4 1.1,0.1 2.8,0.1 3.7,1.4 3.7,3.4 2.4,5.6 0.6,6"],
 ".": ["1.9,5.8 2.1,6"], ",": ["2.1,5.6 1.6,6.9"], "'": ["2.1,-0.2 1.8,1.3"], "-": ["0.8,3.1 3.2,3.1"],
}
GAP = 2.1                                              # between letters, in grid steps
NARROW = {"I": 1.6, ".": 1.4, ",": 1.4, "'": 1.2, "1": 3.2, "J": 3.8, " ": 2.6}


def points(stroke):
    curve = stroke.startswith("c")
    p = [tuple(float(v) for v in q.split(",")) for q in stroke.lstrip("c").split()]
    if not curve or len(p) < 3:
        return p
    out = []
    q = [p[0]] + p + [p[-1]]
    for i in range(1, len(q) - 2):                       # Catmull-Rom through the points
        a, b, c, d = q[i - 1], q[i], q[i + 1], q[i + 2]
        for s in range(10):
            t = s / 10
            out.append(tuple(0.5 * (2 * b[k] + (c[k] - a[k]) * t + (2 * a[k] - 5 * b[k] + 4 * c[k] - d[k]) * t * t
                                    + (3 * b[k] - a[k] - 3 * c[k] + d[k]) * t ** 3) for k in (0, 1)))
    return out + [p[-1]]


def width(text):
    return sum(NARROW.get(c, 4.0) + GAP for c in text) - GAP


def noise(size, cell, contrast, seed):
    random.seed(seed)
    w, h = max(2, size[0] // cell), max(2, size[1] // cell)
    n = Image.effect_noise((w, h), contrast).resize(size, Image.BICUBIC)
    return n


def letter(draw, c, x, y, u, pen, hand, rnd):
    """One letter with its upper left at x, y; u is a grid step in pixels, pen the brush's width, hand how unsteady."""
    lean = rnd.uniform(-0.05, 0.05) * hand
    grow = 1 + rnd.uniform(-0.06, 0.06) * hand
    off = (rnd.uniform(-0.25, 0.25) * hand, rnd.uniform(-0.25, 0.25) * hand)
    k = 1 if c != "I" else 0
    left = -1.2 if c in "I.,'" else (-0.4 if c == "1" else 0)
    for s in STROKES[c]:
        p = [((q[0] + left) * grow + off[0] - (q[1] - 3) * lean * 4, q[1] * grow + off[1]) for q in points(s)]
        # walked in small steps, the line wandering a little and the brush spreading where it starts
        drift = [rnd.uniform(-1, 1) * 0.10 * hand for _ in range(4)]
        n_all = 0
        for i in range(len(p) - 1):
            (x0, y0), (x1, y1) = p[i], p[i + 1]
            length = math.hypot(x1 - x0, y1 - y0)
            n = max(2, int(length * u / max(3, pen * 0.12)))
            for j in range(n + 1):
                t = j / n
                w = n_all / 30.0
                wob = drift[0] * math.sin(w + drift[1] * 40) + drift[2] * math.sin(w * 2.3 + drift[3] * 40)
                cx = x + (x0 + (x1 - x0) * t + wob) * u
                cy = y + (y0 + (y1 - y0) * t + wob * 0.6) * u
                r = pen * 0.5 * (1.0 + 0.16 * math.exp(-n_all / 6.0))
                draw(cx, cy, r, math.atan2(y1 - y0, x1 - x0))
                n_all += 1


def lay(lines, w, h, u, pen, hand, seed, flat=0.55, angle=-0.35):
    """Lines of text, each (text, x, y) in pixels, as a mask. The brush is flat: thinner along `angle`."""
    im = Image.new("L", (w, h), 0)
    d = ImageDraw.Draw(im)
    rnd = random.Random(seed)
    ca, sa = math.cos(angle), math.sin(angle)

    def dab(cx, cy, r, _dir):
        a, b = r, r * flat
        d.polygon([(cx + (a * px) * ca - (b * py) * sa, cy + (a * px) * sa + (b * py) * ca)
                   for px, py in ((-1, -1), (1, -1), (1, 1), (-1, 1))], fill=255)
    for text, x, y, *more in lines:
        uu = u * (more[0] if more else 1.0)
        for c in text.upper():
            if c in STROKES:
                letter(dab, c, x, y, uu, pen * (more[0] if more else 1.0), hand, rnd)
            x += (NARROW.get(c, 4.0) + GAP) * uu
    return im.filter(ImageFilter.GaussianBlur(2.2))


def wear(mask, seed, worn=0.35, dry=0.0, fine=7):
    """Paint that has been walked on: gone in patches and specks, thin along its strokes where the brush ran dry."""
    s = mask.size
    coarse = noise(s, 46, 70, seed)
    speck = noise(s, fine, 90, seed + 1)
    mix = Image.blend(coarse, speck, 0.55).filter(ImageFilter.GaussianBlur(1.5))
    cut = int(128 - 60 * (1 - worn) + 12)
    hole = mix.point(lambda v: 0 if v < cut - 18 else (255 if v > cut + 14 else int((v - cut + 18) * 255 / 32)))
    out = ImageChops.multiply(mask, hole)
    if dry > 0:
        streak = Image.effect_noise((s[0] // 160, s[1] // 5), 110).resize(s, Image.BICUBIC)
        streak = streak.point(lambda v: int(255 * min(1.0, max(0.0, (v - 70) / 70.0)) * dry + 255 * (1 - dry)))
        out = ImageChops.multiply(out, streak)
    return out


def save(mask, name):
    im = Image.new("LA", mask.size, 255)
    im.putalpha(mask)
    im.save(os.path.join(OUT, name + ".png"), optimize=False, compress_level=6)
    print(name, mask.size)


def script(name):
    t = open(os.path.join(ROOT, "story", "script.md"), encoding="utf-8").read()
    m = re.search(r"^## %s\n(.*?)(?=^##? |\Z)" % name, t, re.S | re.M)
    lines = [l for l in m.group(1).strip().split("\n") if not l.startswith((">", "["))]
    while lines and not lines[0].strip():
        lines.pop(0)
    return lines


def numbers():
    """The ten figures side by side, as a stencil leaves them: thick, even, with the bridges of the plate unpainted."""
    cell = W // 10
    h = 1280
    im = Image.new("L", (W, h), 0)
    u = cell / 6.2
    for i in range(10):
        one = Image.new("L", (cell, h), 0)
        d = ImageDraw.Draw(one)

        def dab(cx, cy, r, _a):
            d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=255)
        letter(dab, str(i), cell * 0.5 - 2 * u, h * 0.5 - 3 * u * 1.18, u * 1.0, u * 1.15, 0.0, random.Random(i))
        for y in (0.315, 0.685) if i in (0, 6, 8, 9, 3) else (0.5,):
            d.rectangle((0, h * y - u * 0.17, cell, h * y + u * 0.17), fill=0) if i not in (1, 7, 4) else None
        if i in (1, 7, 4):
            d.rectangle((0, h * 0.56 - u * 0.17, cell, h * 0.56 + u * 0.17), fill=0)
        im.paste(one, (i * cell, 0))
    im = im.filter(ImageFilter.GaussianBlur(5)).point(lambda v: 255 if v > 150 else (0 if v < 96 else int((v - 96) * 255 / 54)))
    over = im.filter(ImageFilter.GaussianBlur(26)).point(lambda v: int(v * 0.10))       # what got under the plate
    save(ImageChops.lighter(wear(im, 11, 0.22), wear(over, 12, 0.6)), "numbers")


def wrap(text, u, most):
    out, line = [], ""
    for word in text.split():
        if line and width(line + " " + word) * u > most:
            out.append(line)
            line = word
        else:
            line = (line + " " + word).strip()
    return out + [line]


def rules():
    """Hruska's rules, in a loader's capitals, with a wide brush; the seventh in other paint, so in a picture of its own."""
    raw = script("rules")
    u, pen = 31, 34
    gap = 6 * u + 118
    lines, y = [("THE LINE", 260, 170, 2.6)], 170 + int(6 * u * 2.6) + 190
    seventh = []
    for l in raw[1:]:
        if not l.strip():
            continue
        if l.startswith("HRUSKA"):
            y += 50
            lines.append(("HRUSKA", W - 1900, y, 1.35))
            y += int(6 * u * 1.35) + 170
            continue
        m = re.match(r"(\d)\. (.*)", l)
        to = seventh if m.group(1) == "7" else lines
        to.append((m.group(1) + ".", 250, y))
        for part in wrap(m.group(2), u, W - 1000):
            to.append((part, 640, y))
            y += gap
        y += 60
    h = int(math.ceil((y + 120) / 256.0) * 256)
    top = seventh[0][2] - 110
    save(wear(lay(lines, W, (top + 230) // 128 * 128, u, pen, 0.9, 5), 21, 0.10, 0.5), "rules")
    save(wear(lay([(t, x, y - top) for t, x, y in seventh], W, (h - top) // 128 * 128, u, pen * 1.1, 1.0, 9), 23, 0.08, 0.6), "rules_seventh")


def back_of_the_line():
    l = script("back_of_the_line")
    u = 72
    im = lay([(l[0], (W - width(l[0]) * u) / 2, 170), (l[1], (W - width(l[1]) * u) / 2, 170 + 6 * u + 330)], W, 1664, u, 96, 0.5, 31)
    save(wear(im, 32, 0.2, 0.3), "back_of_the_line")


def far_side():
    """Grease pencil, in a hurry, on steel."""
    raw = [l for l in script("far_side")]
    u, pen, y, lines = 46, 17, 150, []
    rnd = random.Random(4)
    split = []
    for l in raw:
        split += wrap(l, u, W - 900) if l.strip() else [l]
    for l in split:
        big = l.strip() == "HRUSKA"
        if not l.strip():
            y += 120
            continue
        lines.append((l, 260 + rnd.uniform(-60, 160), y, 1.9 if big else 1.0))
        y += int(6 * u * (1.9 if big else 1.0)) + 120
    h = int(math.ceil((y + 100) / 256.0) * 256)
    save(wear(lay(lines, W, h, u, pen, 2.1, 8, flat=0.8), 42, 0.0, 0.5, 5), "far_side")


def animals():
    """The safety office's notice at the head of the mine lift: ruled lines and an even hand."""
    u, pen, y = 40, 30, 120
    lines = [("SAFETY OFFICE", 220, y, 1.5)]
    y += int(6 * u * 1.5) + 90
    lines.append(("LEVEL FOUR AND BELOW", 220, y, 1.0))
    y += 6 * u + 260
    for l in script("animals"):
        if not l.strip():
            continue
        name, rest = l.split(". ", 1) if not l.startswith("None") else ("", l)
        if name:
            lines.append((name, 220, y, 1.25))
            for part in wrap(rest, u, W - 3500):
                lines.append((part, 3150, y + 30))
                y += 6 * u + 110
            y += 110
        else:
            y += 160
            for part in wrap(rest, u, W - 500):
                lines.append((part, 220, y))
                y += 6 * u + 110
    h = int(math.ceil((y + 80) / 256.0) * 256)
    save(wear(lay(lines, W, h, u, pen, 0.35, 14, flat=0.8), 51, 0.16, 0.25), "animals")


ALL = {"animals": animals, "numbers": numbers, "rules": rules, "back_of_the_line": back_of_the_line, "far_side": far_side}
if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    for n in sys.argv[1:] or ALL:
        ALL[n]()
