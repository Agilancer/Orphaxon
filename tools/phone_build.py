# Builds the whole game for the browser and for phones:
#   python tools/phone_build.py <godot console exe> [out folder, build/phone if not said] [--web-only]
#
# The 8K originals are not touched. A light copy of the project is made in build/phone_src, with the kit's pictures made
# smaller there, and that is what is exported:
#   index.*                      the page, the engine, and everything but the kit
#   top_etc2.zip, four_etc2.zip  an area's part of the kit in the form phones keep on the graphics chip
#   top_s3tc.zip, four_s3tc.zip  the same in the form computers do
# scripts/packs.gd fetches an area's part when he gets there. The copy has the feature "light" (scripts ask for it with
# OS.has_feature). It is single-threaded, because GitHub Pages does not send the headers a threaded one needs. GitHub takes
# no file over 100 MB: the build stops if there is one.
import glob
import json
import math
import os
import re
import shutil
import struct
import subprocess
import sys
import zipfile

from PIL import Image

Image.MAX_IMAGE_PIXELS = None
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "build", "phone_src")
args = [a for a in sys.argv[1:] if not a.startswith("--")]
GODOT = args[0]
OUT = os.path.abspath(args[1]) if len(args) > 1 else os.path.join(ROOT, "build", "phone")
# the colours of a thing get this many points to the metre (the view is 11 m high: a phone shows about 98 pixels to the
# metre), its bumps half as many across, how rough it is and what glows a quarter
FINE = 100.0
MOST = 2048
LEAVE = {"scenes/test_area.tscn", "scripts/test_area.gd"}
LIMIT = 100 * 1000 * 1000


# a phone held upright is asked to be turned; on a home screen the page opens like any other game; and who comes with a mouse,
# so most likely on a PC, is told that this is the light copy and where the 8K game is (title.gd takes that away at the start)
HEAD = """<meta name="mobile-web-app-capable" content="yes">
<meta name="apple-mobile-web-app-capable" content="yes">
<meta name="apple-mobile-web-app-status-bar-style" content="black">
<link rel="manifest" href="manifest.json">
<script src="early.js"></script>
<style>html, body { overscroll-behavior: none; -webkit-user-select: none; user-select: none; -webkit-touch-callout: none }
#turn { display: none }
@media (orientation: portrait) and (pointer: coarse) { #turn { display: flex; position: fixed; inset: 0; z-index: 9;
align-items: center; justify-content: center; background: #030304; color: #ffcc75; font: 20px system-ui, sans-serif; letter-spacing: .08em } }
#pc { display: none }
@media (hover: hover) and (pointer: fine) { #pc { display: block; position: fixed; top: 14px; left: 0; right: 0; z-index: 8;
text-align: center; pointer-events: none; color: #e8e2d4; font: 15px system-ui, sans-serif; text-shadow: 0 1px 3px #000 }
#pc a { color: #ffcc75; pointer-events: auto } }
</style>
<script>addEventListener("DOMContentLoaded", () => { const d = document.createElement("div"); d.id = "turn";
d.textContent = "TURN YOUR PHONE ON ITS SIDE"; 
const p = document.createElement("div"); p.id = "pc";
p.innerHTML = "This is the light version, made for phones and browsers. <a href='https://github.com/Agilancer/Orphaxon#play-it' target='_blank' rel='noopener'>The full 8K game for PC is here.</a>";
document.body.append(d, p); });</script>"""
MANIFEST = {"name": "Orphaxon", "short_name": "Orphaxon", "start_url": "index.html", "display": "fullscreen", "orientation": "landscape",
            "background_color": "#030304", "theme_color": "#030304",
            "icons": [{"src": "index.apple-touch-icon.png", "sizes": "180x180", "type": "image/png"}]}


def run(*a):
    r = subprocess.run([GODOT, "--headless", "--path", SRC, *a], capture_output=True, text=True, encoding="utf-8", errors="replace")
    said = r.stdout + r.stderr
    bad = [l for l in said.splitlines() if re.search(r"SCRIPT ERROR|Parse Error|SHADER ERROR|Failed to export|^ERROR", l)
           and not re.search(r"leaked|never freed|still in use|Pages in use", l)]
    for l in bad[:20]:
        print("   ", l)
    return said


def areas():
    """What World says: area -> the sheets its rooms use."""
    f = os.path.join(ROOT, "build", "areas.gd")
    with open(f, "w", newline="\n") as h:
        h.write("extends SceneTree\nfunc _init() -> void:\n\tfor a: String in World.AREAS:\n"
                "\t\tprint(\"AREA %s %s\" % [a, \",\".join(PackedStringArray(World.sheets(a)))])\n\tquit()\n")
    # a script that is new has to be known to the project before another can name it
    subprocess.run([GODOT, "--headless", "--path", ROOT, "--import"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    r = subprocess.run([GODOT, "--headless", "--path", ROOT, "--script", f], capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=180)
    got = {m[1]: m[2].split(",") for m in re.finditer(r"^AREA (\S+) (\S+)\s*$", r.stdout, re.M)}
    assert got, r.stdout + r.stderr
    return got


def reader(g, data, i):
    """A function that gives the n-th entry of one of the sheet's lists."""
    a = g["accessors"][i]
    v = g["bufferViews"][a["bufferView"]]
    form = "<" + {"SCALAR": 1, "VEC2": 2, "VEC3": 3}[a["type"]] * {5126: "f", 5123: "H", 5125: "I", 5121: "B"}[a["componentType"]]
    at = v.get("byteOffset", 0) + a.get("byteOffset", 0)
    step = v.get("byteStride", 0) or struct.calcsize(form)
    return lambda n: struct.unpack_from(form, data, at + n * step), a["count"]


def across(sheet):
    """How many points across a sheet's colours need: from every ninth triangle, its size in metres and on the picture."""
    d = os.path.join(ROOT, "assets", "kit", sheet)
    g = json.load(open(os.path.join(d, os.path.basename(sheet) + ".gltf"), encoding="utf-8"))
    data = open(os.path.join(d, g["buffers"][0]["uri"]), "rb").read()
    metres = part = 0.0
    for m in g["meshes"]:
        for p in m["primitives"]:
            (x, _), (u, _) = reader(g, data, p["attributes"]["POSITION"]), reader(g, data, p["attributes"]["TEXCOORD_0"])
            t, n = reader(g, data, p["indices"])
            for k in range(0, n - 2, 27):
                q = [t(k + c)[0] for c in range(3)]
                a, b, c = (x(i) for i in q)
                e, f = [b[i] - a[i] for i in range(3)], [c[i] - a[i] for i in range(3)]
                metres += math.hypot(e[1] * f[2] - e[2] * f[1], e[2] * f[0] - e[0] * f[2], e[0] * f[1] - e[1] * f[0]) / 2
                a, b, c = (u(i) for i in q)
                part += abs((b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0])) / 2
    want = FINE * math.sqrt(metres / max(part, 1e-9) * min(1.0, part * 9))
    return int(min(MOST, max(512, 2 ** round(math.log2(want)))))


GLOBALS = """
[shader_globals]

noise_flat={
"type": "sampler2D",
"value": ""
}
noise_sum={
"type": "sampler2D",
"value": ""
}
noise_deep={
"type": "sampler3D",
"value": ""
}
noise_slope={
"type": "sampler3D",
"value": ""
}
"""


def copy_project(sheets):
    for part in ("scripts", "scenes", "shaders", "levels", "story", "assets/hero", "assets/paint", "assets/ui"):
        for f in glob.glob(os.path.join(ROOT, part, "**", "*"), recursive=True):
            rel = os.path.relpath(f, ROOT).replace("\\", "/")
            if os.path.isdir(f) or "/source/" in rel or rel in LEAVE or rel.removesuffix(".uid") in LEAVE:
                continue
            if rel.startswith("assets/paint/") and rel.endswith(".png.import"):
                settings(f, rel, {"process/size_limit": "2048"})
                continue
            if rel.startswith("assets/hero/") and rel.endswith(".jpg.import"):
                settings(f, rel, {"process/size_limit": "2048", "compress/mode": "2"})
                continue
            own = os.path.join(ROOT, "tools", "light", rel)         # the phones' own, where they have one
            put(own if os.path.exists(own) else f, rel)
    for f in ("project.godot", "icon.svg", "icon.svg.import", "splash.png", "splash.png.import"):
        if os.path.exists(os.path.join(ROOT, f)):
            put(os.path.join(ROOT, f), f)
    with open(os.path.join(SRC, "project.godot"), "a", encoding="utf-8", newline="") as h:
        h.write(GLOBALS)
    for f in glob.glob(os.path.join(ROOT, "assets", "kit", "*.json")):
        put(f, os.path.relpath(f, ROOT))
    put(os.path.join(ROOT, "tools", "light", "light_mesh.gd"), "light_mesh.gd")
    put(os.path.join(ROOT, "tools", "light", "noise_make.gd"), "noise_make.gd")
    said = "".join(open(f, encoding="utf-8").read() for f in glob.glob(os.path.join(ROOT, "levels", "*.txt")) + glob.glob(os.path.join(ROOT, "scripts", "*.gd")))
    used = sorted({m for m in re.findall(r"\b([a-z0-9_]+/[a-z0-9_]+)", said) if os.path.isdir(os.path.join(ROOT, "assets", "kit", m.split("/")[0]))})
    with open(os.path.join(SRC, "used.json"), "w", newline="\n") as h:
        json.dump(used, h)
    assert len(used) > 80, "the pieces the game asks for were not found"
    # Godot imports a sheet again only when the sheet itself has changed, and not when this list or the script has
    stamp = os.path.join(SRC, "stamp.txt")
    now = json.dumps(used) + open(os.path.join(ROOT, "tools", "light", "light_mesh.gd"), encoding="utf-8").read()
    if not os.path.exists(stamp) or open(stamp, encoding="utf-8").read() != now:
        for f in glob.glob(os.path.join(SRC, ".godot", "imported", "*.gltf-*")):
            os.remove(f)
        open(stamp, "w", encoding="utf-8", newline="").write(now)
    for s in sorted(sheets):
        size = across(s)
        d = os.path.join(ROOT, "assets", "kit", s)
        for f in glob.glob(os.path.join(d, "*")):
            rel = os.path.relpath(f, ROOT)
            if f.endswith(".gltf.import"):
                settings(f, rel, {"meshes/generate_lods": "false", "meshes/create_shadow_meshes": "false",
                                  "import_script/path": '"res://light_mesh.gd"'})
                continue
            if not f.endswith(".jpg"):
                put(f, rel)
                continue
            k = f.rsplit("_", 1)[1][:-4]
            n = max(256, {"basecolor": size, "normal": size // 2}.get(k, size // 4))
            small(f, rel, n)
        print("  %-28s %5d" % (s, size))


def put(f, rel):
    to = os.path.join(SRC, rel)
    os.makedirs(os.path.dirname(to), exist_ok=True)
    if not os.path.exists(to) or os.path.getmtime(to) != os.path.getmtime(f) or os.path.getsize(to) != os.path.getsize(f):
        shutil.copy2(f, to)


def settings(f, rel, what):
    """An .import file with some of its settings changed. Written once: Godot adds to it afterwards."""
    to = os.path.join(SRC, rel)
    if os.path.exists(to) and all("%s=%s" % k in open(to, encoding="utf-8").read() for k in what.items()):
        return
    t = open(f, encoding="utf-8").read()
    for k, v in what.items():
        t, n = re.subn(r"(?m)^%s=.*$" % re.escape(k), lambda _: "%s=%s" % (k, v), t)
        assert n == 1, (rel, k)
    os.makedirs(os.path.dirname(to), exist_ok=True)
    open(to, "w", encoding="utf-8", newline="\n").write(t)


def small(f, rel, n):
    to = os.path.join(SRC, rel)
    os.makedirs(os.path.dirname(to), exist_ok=True)
    if os.path.exists(to) and os.path.getmtime(to) >= os.path.getmtime(f):
        with Image.open(to) as im:
            if im.width == n:
                return
    with Image.open(f) as im:
        im.draft("RGB", (n * 2, n * 2))
        im.convert("RGB").resize((n, n), Image.LANCZOS).save(to, quality=95, subsampling=0)


def presets():
    t = open(os.path.join(ROOT, "export_presets.cfg"), encoding="utf-8").read()
    t = t.replace('custom_features=""', 'custom_features="light"')
    t = re.sub(r'include_filter="[^"]*"', 'include_filter="levels/*.txt, story/script.md, assets/kit/*.json"', t)
    t = re.sub(r'exclude_filter="[^"]*"', 'exclude_filter="assets/kit/*, export_presets.cfg"', t)
    t = re.sub(r'export_path="[^"]*"', 'export_path=""', t)
    head = HEAD.replace("\n", "").replace('"', '\\"')
    t, n = re.subn(r'(?m)^html/head_include="(.*)"$', lambda m: 'html/head_include="%s%s"' % (m[1], head), t)
    assert n == 1
    kit = t.replace("[preset.0", "[preset.1").replace('name="Web"', 'name="Kit"').replace('exclude_filter="assets/kit/*, ', 'exclude_filter="')
    open(os.path.join(SRC, "export_presets.cfg"), "w", encoding="utf-8", newline="\n").write(t.rstrip() + "\n\n" + kit)


def parts(by_area):
    """The kit's files out of one large export, sorted by area and by the form of their pictures."""
    whole = os.path.join(ROOT, "build", "phone_kit.zip")
    if os.path.exists(whole):
        os.remove(whole)
    run("--export-pack", "Kit", whole)
    z = zipfile.ZipFile(whole)
    names = z.namelist()
    sheet_of = {}
    for n in names:
        m = re.match(r"assets/kit/(.+)/[^/]+\.(?:import|remap)$", n)
        if not m:
            continue
        sheet_of[n] = m[1]
        for d in re.findall(r'"res://(\.godot/[^"]+)"', z.read(n).decode("utf-8", "replace")):
            sheet_of[d] = m[1]
    for area, sheets in by_area.items():
        for form, other in (("etc2", "s3tc"), ("s3tc", "etc2")):
            f = os.path.join(OUT, "%s_%s.zip" % (area, form))
            with zipfile.ZipFile(f, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as o:
                for n in names:
                    if sheet_of.get(n) in sheets and not n.endswith(".%s.ctex" % other):
                        o.writestr(zipfile.ZipInfo(n, (2026, 1, 1, 0, 0, 0)), z.read(n), zipfile.ZIP_DEFLATED, 9)
    z.close()


by_area = areas()
os.makedirs(SRC, exist_ok=True)
os.makedirs(OUT, exist_ok=True)
open(os.path.join(OUT, ".gdignore"), "a").close()
print("the copy")
copy_project({s for l in by_area.values() for s in l})
presets()
print("importing")
was = now = 0
for l in re.findall(r"^LIGHT (\S+) (\d+) (\d+)", run("--import"), re.M):
    was, now = was + int(l[1]), now + int(l[2])
if was:
    print("  %d k triangles of %d k" % (now / 1000, was / 1000))
print("exporting")
noise, maker = os.path.join(SRC, "noise.res"), os.path.join(ROOT, "tools", "light", "noise_make.gd")
if not os.path.exists(noise) or os.path.getmtime(noise) < os.path.getmtime(maker):
    run("--script", "res://noise_make.gd")
    assert os.path.exists(noise), "the noise was not made"
run("--export-release", "Web", os.path.join(OUT, "index.html"))
shutil.copy(os.path.join(ROOT, "tools", "light", "early.js"), OUT)
with open(os.path.join(OUT, "manifest.json"), "w") as h:
    json.dump(MANIFEST, h)
if "--web-only" not in sys.argv:
    parts(by_area)
over = []
for f in sorted(os.listdir(OUT)):
    n = os.path.getsize(os.path.join(OUT, f))
    print("%8.2f MB  %s" % (n / 1e6, f))
    if n > LIMIT:
        over.append(f)
if over:
    sys.exit("too large for GitHub: " + ", ".join(over))
