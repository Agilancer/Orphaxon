# Makes the game's asset kit (assets/kit) from the sheets Tripo made ("!@ TRIPO MODELS/Kit").
#
#   blender -b --factory-startup --python tools/blender/kit.py -- doors stations ...     (no names: every sheet)
# or in an open Blender, a step at a time (its other scenes are left alone):
#   import kit, kit_queue; kit_queue.run([(kit.build, "doors"), (kit.build, "stations")], "<log file>")
#
# A sheet is one model holding several separate pieces, about a metre across, with one set of pictures between them and
# one to two million triangles. For each sheet this:
#   - takes it apart into its pieces (a piece is everything whose boxes touch)
#   - turns each piece upright and toward the camera, brings it to its size in metres, and puts its origin where it rests
#     (kit_pieces.py says how, piece by piece)
#   - makes what should be straight and flat so (straighten.py), where kit_pieces.py asks for it
#   - makes it light: down to its triangle budget, the relief that is lost drawn into a new normal picture from the full
#     model, so the light still falls on every bolt and groove
#   - makes a picture of what glows (GLOW), and brings the cave rock to the colour of the cave tunnel's
#   - gives every picture 8192 pixels a side, and tells Godot to take them in at that size. Tripo's colour pictures are
#     that size as they come and are passed on untouched; the relief is drawn anew at that size; its roughness and metal
#     pictures come at 4096 and are enlarged
#   - writes assets/kit/<sheet>/<sheet>.gltf with its pictures beside it, in the plain form Godot reads (Tripo's own
#     files are packed with meshopt, which Godot 4.7 does not)
# The enemies are made ready by tools/blender/kit_enemies.py.

import bpy
import bmesh
import gc
import json
import math
import os
import sys
import time
import numpy as np
from mathutils import Matrix, Vector

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
SRC = os.path.join(ROOT, "!@ TRIPO MODELS", "Kit")
OUT = os.path.join(ROOT, "assets", "kit")
sys.dont_write_bytecode = True
sys.path.insert(0, HERE)
from kit_pieces import SHEETS  # noqa: E402
import rails  # noqa: E402
import straighten  # noqa: E402

PX = 8192                 # pixels a side of every picture
LUM = np.array([0.2126, 0.7152, 0.0722], np.float32)

# What glows on a sheet: spans of hue (degrees; red 0, yellow 60, green 120, cyan 180, blue 240), with the least
# saturation and brightness the picture must have there. The second number is how strongly it shines in the game.
BLUE = (165, 222, 0.50, 0.42)
RED = (345, 10, 0.72, 0.45)
GLOW = {
    "doors": ([BLUE, (350, 10, 0.72, 0.55)], 2.5),
    "stations": ([BLUE], 2.5),
    "pickups": ([BLUE, (12, 32, 0.80, 0.80)], 2.5),
    "structure": ([BLUE], 2.5),
    "pipes_lights": ([BLUE, (350, 8, 0.80, 0.50)], 2.0),
    "wreckage": ([BLUE], 2.0),
    "dead_crew": ([BLUE], 2.0),
    "infestation_walls": ([(8, 60, 0.55, 0.62)], 1.5),
    "infestation_floors": ([(52, 80, 0.75, 0.50)], 2.0),
    "cave_life": ([(160, 225, 0.45, 0.40)], 0.6),
    "base_exterior": ([BLUE, (350, 8, 0.80, 0.50)], 2.5),
    "gunship": ([(190, 235, 0.50, 0.50)], 2.5),
    "walls_windows": ([BLUE], 2.5),
    "stairs_catwalks": ([BLUE], 2.5),
    "doors_2": ([(145, 180, 0.50, 0.50), (53, 64, 0.72, 0.82), (225, 242, 0.55, 0.55)], 2.5),
    "hazards": ([BLUE, RED], 2.5),
    "pickups_2": ([BLUE, (125, 152, 0.60, 0.50), (10, 34, 0.80, 0.70)], 2.0),
    "security": ([RED, BLUE], 2.5),
    "lab": ([BLUE], 0.35),
    "medical": ([BLUE], 2.0),
    "crew_quarters": ([BLUE], 2.0),
    "reactor": ([BLUE, RED], 2.5),
    "cargo": ([BLUE], 2.0),
    "control_room": ([BLUE], 0.8),
    "greenhouse": ([BLUE, (240, 285, 0.35, 0.55)], 2.5),
    "mine": ([BLUE], 2.0),
    "vehicles": ([BLUE], 2.0),
    "infestation_growths": ([BLUE, (52, 80, 0.60, 0.60)], 1.8),
    "ruins": ([(165, 200, 0.55, 0.50)], 2.2),
    "lava": ([(0, 70, 0.75, 0.50)], 3.0),
    "flooded_cave": ([(168, 194, 0.55, 0.62)], 1.0),
    "doorways": ([BLUE], 2.0),
    "spitter": ([(14, 62, 0.62, 0.55), (75, 130, 0.5, 0.5)], 2.0),
    "drifter": ([(165, 215, 0.35, 0.6), (270, 320, 0.4, 0.6)], 1.8),
    "shroud": ([(0, 359, -0.1, 0.80)], 1.6),
    "airlock_gate": ([BLUE], 2.5),
    "water_tanks": ([(160, 196, 0.42, 0.30)], 0.7),
    "cold_store": ([(178, 205, 0.28, 0.62)], 0.8),
    "reactor_core": ([(172, 205, 0.45, 0.40)], 1.6),
    "hanging_hive": ([(14, 52, 0.60, 0.62)], 2.2),
    "launch_tower": ([(290, 335, 0.5, 0.4), (205, 235, 0.5, 0.5)], 2.5),
    "upgrades_worn": ([(200, 232, 0.55, 0.55), (28, 48, 0.75, 0.82), (268, 305, 0.45, 0.6), (125, 160, 0.6, 0.5)], 2.0),
    "upgrades_beams": ([(100, 155, 0.5, 0.45), (180, 215, 0.35, 0.6), (0, 60, 0.8, 0.55), (262, 300, 0.5, 0.55)], 1.6),
    "upgrades_supplies": ([(165, 195, 0.5, 0.45), (48, 70, 0.55, 0.75), (120, 160, 0.4, 0.6)], 1.3),
}


def log(*a):
    print("KIT", *a, flush=True)


def only(objs, active=None):
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = active or objs[0]


def coords(me):
    co = np.empty(len(me.vertices) * 3, np.float32)
    me.vertices.foreach_get("co", co)
    return co.reshape(-1, 3)


# ---- taking a sheet apart ---------------------------------------------------------------------------------------------

def box(o):
    ws = [o.matrix_world @ Vector(c) for c in o.bound_box]
    return [min(v[i] for v in ws) for i in range(3)], [max(v[i] for v in ws) for i in range(3)]


def spare():
    """Gigabytes this computer can still hand out: what is left of its memory and its page file together."""
    if os.name != "nt":
        return 999.0
    import ctypes

    class Status(ctypes.Structure):
        _fields_ = [("length", ctypes.c_ulong), ("load", ctypes.c_ulong)] + [
            (n, ctypes.c_ulonglong) for n in ("ram", "ram_left", "page", "page_left", "own", "own_left", "more")]
    st = Status()
    st.length = ctypes.sizeof(Status)
    ctypes.windll.kernel32.GlobalMemoryStatusEx(ctypes.byref(st))
    return st.page_left / 2 ** 30


def need(gb, what):
    """Stops before the work rather than in the middle of it: a Blender that runs out of memory goes down with
    everything open in it."""
    if spare() < gb + 4:
        gc.collect()                                      # (arrays of the last sheet that Python has not let go of yet)
    left = spare()
    if left < gb:
        raise RuntimeError("only %.1f GB of memory left, %s needs %.0f: close something first" % (left, what, gb))


def safe_copy():
    """Whatever else is open in this Blender, saved beside the sources before the kit's work begins (once a session)."""
    if bpy.app.background or bpy.app.driver_namespace.get("kit_safe_copy"):
        return
    if any(len(s.objects) for s in bpy.data.scenes if s.name != "Kit workshop"):
        folder = os.path.join(ROOT, "!@ TRIPO MODELS", "Blender rescue")
        os.makedirs(folder, exist_ok=True)
        path = os.path.join(folder, time.strftime("open in Blender %Y-%m-%d %H.%M.blend"))
        bpy.ops.wm.save_as_mainfile(filepath=path, copy=True)
        log("what was open is saved in", path)
    bpy.app.driver_namespace["kit_safe_copy"] = True


KINDS = ("objects", "meshes", "armatures", "materials", "images", "actions", "cameras", "lights", "node_groups")


def workshop():
    """A scene of the kit's own, emptied: whatever else is open in this Blender is left as it is."""
    safe_copy()
    sc = bpy.data.scenes.get("Kit workshop") or bpy.data.scenes.new("Kit workshop")
    for w in bpy.context.window_manager.windows:
        w.scene = sc
    had = set(sc.get("made", "").split("\n"))
    for o in list(sc.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    for kind in KINDS[1:]:
        for d in list(getattr(bpy.data, kind)):
            if kind + "/" + d.name in had and d.users - d.use_fake_user <= 0:
                getattr(bpy.data, kind).remove(d)
    need(6, "a sheet")
    sc["before"] = "\n".join(k + "/" + d.name for k in KINDS for d in getattr(bpy.data, k))
    return sc


def sweep():
    """What was made since workshop() and nothing uses any more, thrown out: the full models and their pictures are
    gigabytes."""
    before = set(bpy.data.scenes["Kit workshop"]["before"].splitlines())
    for kind in ("meshes", "materials", "images"):
        for d in list(getattr(bpy.data, kind)):
            if d.users == 0 and kind + "/" + d.name not in before:
                getattr(bpy.data, kind).remove(d)
    gc.collect()


def remember():
    """Notes what was made since workshop(), for the next one to clear away."""
    sc = bpy.data.scenes["Kit workshop"]
    before = set(sc["before"].split("\n"))
    sc["made"] = "\n".join(n for k in KINDS for n in (k + "/" + d.name for d in getattr(bpy.data, k)) if n not in before)


def split(path, flip, margin=0.004, least=200):
    """The sheet's pieces, top row first and left to right. Parts whose boxes come within `margin` of the sheet's width
    are one piece; specks of fewer than `least` faces go with the piece nearest to them."""
    bpy.ops.import_scene.gltf(filepath=path)
    sc = bpy.context.scene
    meshes = [o for o in sc.objects if o.type == "MESH"]
    for o in meshes:
        mw = o.matrix_world.copy()
        o.parent = None
        o.matrix_world = mw
    for o in list(sc.objects):
        if o.type != "MESH":
            bpy.data.objects.remove(o, do_unlink=True)
    only(meshes)
    if len(meshes) > 1:
        bpy.ops.object.join()
    src = bpy.context.view_layer.objects.active
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
    bpy.context.view_layer.update()
    if src.dimensions.y > src.dimensions.x:               # the long side of the sheet along x
        src.data.transform(Matrix.Rotation(math.pi / 2, 4, "Z"))
    if flip:                                              # what Tripo exports faces away (+Y); its own files face -Y
        src.data.transform(Matrix.Rotation(math.pi, 4, "Z"))
    src.data.update()
    bpy.context.view_layer.update()
    m = max(src.dimensions) * margin
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.separate(type="LOOSE")
    bpy.ops.object.mode_set(mode="OBJECT")
    parts = [o for o in sc.objects if o.type == "MESH"]
    boxes = [box(o) for o in parts]
    parent = list(range(len(parts)))

    def find(i):
        while parent[i] != i:
            parent[i] = parent[parent[i]]
            i = parent[i]
        return i

    order = sorted(range(len(parts)), key=lambda i: boxes[i][0][0])
    for n, i in enumerate(order):
        for j in order[n + 1:]:
            (al, ah), (bl, bh) = boxes[i], boxes[j]
            if bl[0] - m > ah[0]:
                break
            if all(al[k] - m <= bh[k] and bl[k] - m <= ah[k] for k in range(3)):
                parent[find(i)] = find(j)
    groups = {}
    for i in range(len(parts)):
        groups.setdefault(find(i), []).append(i)
    faces = {g: sum(len(parts[i].data.polygons) for i in groups[g]) for g in groups}
    big = [groups[g] for g in groups if faces[g] >= least]

    def away(g, c):
        lo = [min(boxes[i][0][k] for i in g) for k in range(3)]
        hi = [max(boxes[i][1][k] for i in g) for k in range(3)]
        return sum(max(lo[k] - c[k], 0, c[k] - hi[k]) ** 2 for k in range(3))

    for g in [groups[g] for g in groups if faces[g] < least]:
        c = [sum(boxes[i][0][k] + boxes[i][1][k] for i in g) / 2 / len(g) for k in range(3)]
        min(big, key=lambda b: away(b, c)).extend(g)
    pieces = []
    for g in big:
        only([parts[i] for i in g])
        if len(g) > 1:
            bpy.ops.object.join()
        pieces.append(bpy.context.view_layer.objects.active)
    pieces.sort(key=lambda o: -box(o)[1][2])
    rows = []
    for p in pieces:
        lo, hi = box(p)[0][2], box(p)[1][2]
        for r in rows:
            if min(hi, r[1]) - max(lo, r[0]) > 0.3 * min(hi - lo, r[1] - r[0]):
                r[2].append(p)
                r[0], r[1] = min(r[0], lo), max(r[1], hi)
                break
        else:
            rows.append([lo, hi, [p]])
    out = []
    for r in sorted(rows, key=lambda r: -r[1]):
        out += sorted(r[2], key=lambda o: sum(box(o)[k][0] for k in (0, 1)))
    return out


def weld(o):
    """Tripo's models come split along the seams of their picture: joined up again they are whole, closed shapes."""
    bm = bmesh.new()
    bm.from_mesh(o.data)
    bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=1e-6)
    bm.to_mesh(o.data)
    bm.free()


def part(o, n):
    """A piece that is really several separate bodies standing close, taken apart into its n largest, left to right."""
    only([o])
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.separate(type="LOOSE")
    bpy.ops.object.mode_set(mode="OBJECT")
    got = sorted(bpy.context.selected_objects, key=lambda q: -len(q.data.polygons))
    for q in got[n:]:
        bpy.data.objects.remove(q)
    return sorted(got[:n], key=lambda q: sum(Vector(c).x for c in q.bound_box))


def cut(o, axis, share):
    """A piece that grew together with another, cut in two by a level (or upright) plane and closed again there."""
    k = "xyz".index(axis)
    co = coords(o.data)
    lo, hi = co.min(0), co.max(0)
    at = Vector((0, 0, 0))
    at[k] = float(lo[k] + share * (hi[k] - lo[k]))
    way = Vector([float(i == k) for i in range(3)])
    out = []
    for upper in (False, True):
        q = o.copy()
        q.data = o.data.copy()
        bpy.context.scene.collection.objects.link(q)
        bm = bmesh.new()
        bm.from_mesh(q.data)
        got = bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=at, plane_no=way,
                                     clear_inner=upper, clear_outer=not upper)
        edges = [e for e in got["geom_cut"] if isinstance(e, bmesh.types.BMEdge)]
        new = bmesh.ops.triangle_fill(bm, edges=edges, use_beauty=True)
        uv = bm.loops.layers.uv.active
        for f in new["geom"]:
            if isinstance(f, bmesh.types.BMFace):         # the new ends take the colour of the edge they were cut from
                for l in f.loops:
                    l[uv].uv = next((m[uv].uv for m in l.vert.link_loops if m.face not in new["geom"]), (0, 0))
        bm.to_mesh(q.data)
        bm.free()
        only([q])                                         # what the cut left behind of the other one
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.mesh.separate(type="LOOSE")
        bpy.ops.object.mode_set(mode="OBJECT")
        bits = sorted(bpy.context.selected_objects, key=lambda b: -len(b.data.polygons))
        for b in bits[1:]:
            bpy.data.objects.remove(b)
        out.append(bits[0])
    bpy.data.objects.remove(o)
    return out


def core(o, turn, radius, deep):
    """What turns inside a housing (a fan's blades and hub), without the housing: every face within `radius` (a share of
    the width) of the hub's line and no deeper than `deep` (a share of the depth) behind the front."""
    o.data.transform(o.matrix_world)
    o.matrix_world = Matrix.Identity(4)
    o.data.transform(Matrix.Rotation(math.radians(turn[2]), 4, "Z") @ Matrix.Rotation(math.radians(turn[1]), 4, "Y")
                     @ Matrix.Rotation(math.radians(turn[0]), 4, "X"))
    co = coords(o.data)
    lo, hi = co.min(0), co.max(0)
    tip = co[co[:, 1] < lo[1] + 0.02 * (hi[1] - lo[1])]
    hub = (tip.min(0) + tip.max(0)) / 2
    wide = float(hi[2] - lo[2])
    c = np.zeros(len(o.data.polygons) * 3, np.float32)
    o.data.polygons.foreach_get("center", c)
    c = c.reshape(-1, 3)
    out = (np.hypot(c[:, 0] - hub[0], c[:, 2] - hub[2]) > radius * wide) | (c[:, 1] > lo[1] + deep * (hi[1] - lo[1]))
    bm = bmesh.new()
    bm.from_mesh(o.data)
    bm.faces.ensure_lookup_table()
    bmesh.ops.delete(bm, geom=[bm.faces[int(i)] for i in np.flatnonzero(out)], context="FACES")
    bm.to_mesh(o.data)
    bm.free()
    return o


def sort_out(found, cfg):
    """The sheet's bodies as its pieces (join, part, cut and leave in kit_pieces.py)."""
    rest = {}
    for group in cfg.get("join", ()):
        for i in group[1:]:
            rest[i] = group[0]
    out = []
    for i, o in enumerate(found, 1):
        if i in rest:
            continue
        others = [found[j - 1] for j in rest if rest[j] == i]
        if i in cfg.get("leave", ()):
            bpy.data.objects.remove(o)
            continue
        if others:
            only([o] + others, o)
            bpy.ops.object.join()
        if i in cfg.get("core", {}):
            out.append(core(o, *cfg["core"][i]))
        elif i in cfg.get("part", {}):
            out += part(o, cfg["part"][i])
        elif i in cfg.get("cut", {}):
            out += cut(o, *cfg["cut"][i])
        else:
            out.append(o)
    return out


# ---- one piece ----------------------------------------------------------------------------------------------------------

def stand(o, p):
    """Turned, and brought to its size."""
    o.data.transform(o.matrix_world)
    o.matrix_world = Matrix.Identity(4)
    R = Matrix.Identity(4)
    for t in (p["turn"] if isinstance(p["turn"], list) else [p["turn"]]):
        R = (Matrix.Rotation(math.radians(t[2]), 4, "Z") @ Matrix.Rotation(math.radians(t[1]), 4, "Y")
             @ Matrix.Rotation(math.radians(t[0]), 4, "X")) @ R
    o.data.transform(R)
    co = coords(o.data)
    lo, hi = co.min(0), co.max(0)
    if "plumb" in p:                                      # a tower that leans: its levels are slid over one another
        ends = []
        for share in p["plumb"]:
            z = lo[2] + share * (hi[2] - lo[2])
            level = co[np.abs(co[:, 2] - z) < 0.015 * (hi[2] - lo[2])]
            ends.append((level.min(0) + level.max(0)) / 2)
        lean = (ends[1] - ends[0]) / (ends[1][2] - ends[0][2])
        S = Matrix.Identity(4)
        S[0][2], S[1][2] = -float(lean[0]), -float(lean[1])
        o.data.transform(S)
        log(p["name"], "leant by %.1f degrees" % math.degrees(math.atan(float(np.hypot(lean[0], lean[1])))))
        co = coords(o.data)
        lo, hi = co.min(0), co.max(0)
    axis, metres = p["size"]
    s = metres / float((hi - lo)["wdh".index(axis)])
    o.data.transform(Matrix.Scale(s, 4))
    seat(o, p)


def seat(o, p):
    """Its origin put where it rests."""
    co = coords(o.data)
    lo, hi = co.min(0), co.max(0)
    mid = (lo + hi) / 2
    base = p["base"]
    if base == "floor":                                   # the middle of what touches the ground, not of the whole
        foot = co[co[:, 2] < lo[2] + 0.06 * (hi[2] - lo[2])]
        f = (foot.min(0) + foot.max(0)) / 2
        at = (f[0], f[1], lo[2] + p.get("sink", 0.0))
    elif base in ("ceiling", "top"):
        at = (mid[0], mid[1], hi[2] - p.get("sink", 0.0))
    elif base == "wall":
        at = (mid[0], hi[1] - p.get("sink", 0.0), mid[2])
    else:
        at = tuple(mid)
    o.data.transform(Matrix.Translation([-float(a) for a in at]))
    o.data.update()


def true_up(o, p, how):
    """What should be straight and flat made so (straighten.py), and its size and seat set again."""
    got = straighten.straighten(o, square=how == "square", say=log)
    if o.data.has_custom_normals:
        only([o])
        bpy.ops.mesh.customdata_custom_splitnormals_clear()
    o.data.shade_smooth()
    co = coords(o.data)
    axis, metres = p["size"]
    o.data.transform(Matrix.Scale(metres / float((co.max(0) - co.min(0))["wdh".index(axis)]), 4))
    seat(o, p)
    return got


def long_parts(o, p):
    """What straighten.py leaves crooked (rails.py)."""
    me = o.data
    tri = np.zeros(len(me.loop_triangles) * 3, np.int32)
    me.loop_triangles.foreach_get("vertices", tri)
    co = coords(me).astype(np.float64)
    for kind in p["rails"] if isinstance(p["rails"], list) else [p["rails"]]:
        for again in range(2):
            got = rails.true(co, tri.reshape(-1, 3), kind)
            if not again:
                log(p["name"] + ":", got)
    me.vertices.foreach_set("co", co.astype(np.float32).ravel())
    me.update()
    seat(o, p)


def tread(o):
    """The origin of what one stands on put level with its surface, not with the edges and bolts that stand above it."""
    co = coords(o.data)
    n, a, c = (np.zeros(len(o.data.polygons) * k, np.float32) for k in (3, 1, 3))
    o.data.polygons.foreach_get("normal", n)
    o.data.polygons.foreach_get("area", a)
    o.data.polygons.foreach_get("center", c)
    z = c.reshape(-1, 3)[:, 2]
    up = (n.reshape(-1, 3)[:, 2] > 0.8) & (z > co[:, 2].max() - 0.6 * np.ptp(co[:, 2]))
    o.data.transform(Matrix.Translation((0, 0, -rails.quantile(z[up], a[up], 0.75))))
    o.data.update()


def lighten(high, tris):
    low = high.copy()
    low.data = high.data.copy()
    bpy.context.scene.collection.objects.link(low)
    only([low])
    if len(low.data.polygons) > tris:
        m = low.modifiers.new("lighter", "DECIMATE")
        m.ratio = tris / len(low.data.polygons)
        m.use_collapse_triangulate = True
        bpy.ops.object.modifier_apply(modifier=m.name)
    if low.data.has_custom_normals:
        bpy.ops.mesh.customdata_custom_splitnormals_clear()
    bpy.ops.object.shade_smooth()
    m = low.modifiers.new("normals", "WEIGHTED_NORMAL")
    m.weight = 50
    bpy.ops.object.modifier_apply(modifier=m.name)
    low.data.validate()                                   # cutting down so far can leave a face twice
    return low


# ---- pictures -----------------------------------------------------------------------------------------------------------

def pictures(mat):
    """The colour, normal and roughness/metal pictures of a sheet's material."""
    bsdf = next(n for n in mat.node_tree.nodes if n.type == "BSDF_PRINCIPLED")

    def back(sock):
        for l in sock.links:
            n = l.from_node
            if n.type == "TEX_IMAGE":
                return n.image
            for s in n.inputs:
                got = back(s)
                if got:
                    return got
        return None
    return back(bsdf.inputs["Base Color"]), back(bsdf.inputs["Normal"]), back(bsdf.inputs["Roughness"])


def read(img):
    w, h = img.size
    px = np.empty(w * h * 4, np.float32)
    img.pixels.foreach_get(px)
    return px.reshape(h, w, 4)


def write(px, path, data=False, quality=92):
    h, w = px.shape[:2]
    img = bpy.data.images.new("write", w, h, alpha=False)
    if data:
        img.colorspace_settings.name = "Non-Color"
    if px.shape[2] == 3 or px.dtype != np.float32:
        full = np.ones((h, w, 4), np.float32)
        full[:, :, :3] = px[:, :, :3]
        if px.dtype == np.uint8:
            full[:, :, :3] /= 255
        px = full
    img.pixels.foreach_set(px.ravel())
    img.file_format = "JPEG"
    img.filepath_raw = path
    img.save(quality=quality)
    bpy.data.images.remove(img)


def keep(img, path):
    """The picture's own file, untouched."""
    with open(path, "wb") as f:
        f.write(img.packed_file.data)


def enlarge(img, path, quality=92):
    """A picture brought up to PX pixels a side."""
    big = img.copy()
    big.scale(PX, PX)
    big.file_format = "JPEG"
    big.filepath_raw = path
    big.save(quality=quality)
    bpy.data.images.remove(big)


def glow(px, spans):
    """What of a colour picture glows, and how much of the picture that is (px itself is turned into it, in strips)."""
    share = 0.0
    for a in range(0, px.shape[0], 1024):
        px[a:a + 1024, :, :3], part = _glow(px[a:a + 1024, :, :3], spans)
        share += part
    return px, share / px.shape[0]


def _glow(c, spans):
    hi, lo = c.max(2), c.min(2)
    d = np.maximum(hi - lo, 1e-5)
    r, g, b = c[:, :, 0], c[:, :, 1], c[:, :, 2]
    hue = np.where(hi == r, ((g - b) / d) % 6, np.where(hi == g, (b - r) / d + 2, (r - g) / d + 4)) * 60
    sat = d / np.maximum(hi, 1e-5)
    step = lambda x, a, w: np.clip((x - a) / w, 0, 1)
    w = np.zeros(c.shape[:2], np.float32)
    for h0, h1, s0, v0 in spans:
        mid, half = ((h0 + h1 + (360 if h1 < h0 else 0)) / 2) % 360, ((h1 - h0) % 360) / 2
        off = np.abs((hue - mid + 180) % 360 - 180)
        w = np.maximum(w, step(half + 6 - off, 0, 6) * step(sat, s0 - 0.08, 0.16) * step(hi, v0 - 0.08, 0.16))
    return c * w[:, :, None], float((w > 0.5).mean()) * c.shape[0]


PART = 4096               # the relief is drawn in parts of this size: all at once at 8192 needs more memory than there is
EDGE = 32                 # pixels that neighbouring parts share, so that nothing shows where they meet


def bake_normals(pairs, mat, name):
    """The full models' relief drawn into one new picture, through the light models laid over them: PX pixels a side, 8
    bits a colour."""
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    sc.cycles.device = "CPU"
    sc.cycles.samples = 4
    sc.cycles.use_denoising = False
    side = PART + 2 * EDGE
    img = bpy.data.images.new(name, side, side, alpha=False)
    img.colorspace_settings.name = "Non-Color"
    target = bpy.data.materials.new("bake")
    target.use_nodes = True
    node = target.node_tree.nodes.new("ShaderNodeTexImage")
    node.image = img
    target.node_tree.nodes.active = node
    everything = [o for pr in pairs for o in pr]
    for o in everything:
        o.hide_render = True
    bk = sc.render.bake
    bk.use_selected_to_active = True
    bk.use_cage = False
    bk.use_clear = False
    bk.margin = 0                                         # spread() does it, when every piece is in
    whole = np.zeros((PX, PX, 3), np.uint8)               # black is where nothing was drawn: no direction is black
    black = np.zeros(side * side * 4, np.float32)
    for high, low in pairs:
        need(4, "drawing the relief")
        low.data.materials.clear()
        low.data.materials.append(target)
        high.hide_render = low.hide_render = False
        reach = max(high.dimensions) * 0.012
        bk.cage_extrusion = reach
        bk.max_ray_distance = reach * 2.5
        layer = low.data.uv_layers.active.data
        own = np.empty(len(layer) * 2, np.float32)
        layer.foreach_get("uv", own)
        at = own.reshape(-1, 3, 2) * PX                   # the corners of its triangles, in pixels
        lo, hi = at.min(1), at.max(1)
        for y in range(0, PX, PART):
            for x in range(0, PX, PART):
                o = np.array([x - EDGE, y - EDGE], np.float32)
                if not ((hi > o) & (lo < o + side)).all(1).any():
                    continue
                layer.foreach_set("uv", ((at - o) / side).ravel())
                low.data.update()
                img.pixels.foreach_set(black)
                img.update()
                only([high, low], low)
                bpy.ops.object.bake(type="NORMAL", normal_space="TANGENT", use_clear=False)
                got = read(img)[EDGE:-EDGE, EDGE:-EDGE, :3]
                got = np.rint(got * 255).astype(np.uint8)
                drawn = got.any(2)
                whole[y:y + PART, x:x + PART][drawn] = got[drawn]
        layer.foreach_set("uv", own)
        low.data.update()
        high.hide_render = low.hide_render = True
        low.data.materials.clear()
        low.data.materials.append(mat)
    for o in everything:
        o.hide_render = False
    bpy.data.images.remove(img)
    bpy.data.materials.remove(target)
    return spread(whole)


def spread(px):
    """What was drawn carried on into the empty parts round it, so that no edge shows when the picture is made smaller
    for the distance: each empty pixel takes what is nearest in ever coarser copies of the picture."""
    levels = []
    h = px.shape[0] // 2
    c, w = np.zeros((h, h, 3), np.float32), np.zeros((h, h, 1), np.float32)
    for a in range(0, h, 512):                            # the full size only in strips
        p = px[2 * a:2 * a + 1024]
        m = p.any(2)[:, :, None].astype(np.float32)
        v = p.astype(np.float32) * m
        c[a:a + 512] = v[::2, ::2] + v[1::2, ::2] + v[::2, 1::2] + v[1::2, 1::2]
        w[a:a + 512] = m[::2, ::2] + m[1::2, ::2] + m[::2, 1::2] + m[1::2, 1::2]
    while True:
        c = np.where(w > 0, c / np.maximum(w, 1e-6), 0)
        levels.append((c, w > 0))
        if c.shape[0] <= 2 or (w > 0).all():
            break
        v, m = c * (w > 0), (w > 0).astype(np.float32)
        c = v[::2, ::2] + v[1::2, ::2] + v[::2, 1::2] + v[1::2, 1::2]
        w = m[::2, ::2] + m[1::2, ::2] + m[::2, 1::2] + m[1::2, 1::2]
    fill = np.where(levels[-1][1], levels[-1][0], np.float32([127.5, 127.5, 255]))
    for c, m in levels[-2::-1]:
        fill = np.where(m, c, fill.repeat(2, 0).repeat(2, 1))
    for a in range(0, h, 512):
        p = px[2 * a:2 * a + 1024]
        m = p.any(2)
        p[~m] = np.rint(fill[a:a + 512].repeat(2, 0).repeat(2, 1)[~m]).astype(np.uint8)
    return px


# ---- a sheet ------------------------------------------------------------------------------------------------------------

def rock_colour(px, low_objs):
    """The cave rock brought to the colour of the cave tunnel's rock (caves.json), keeping its own light and dark."""
    with open(os.path.join(ROOT, "assets", "caves", "caves.json"), encoding="utf-8") as f:
        want = np.array(json.load(f)["rock"], np.float32)
    got = []
    h, w = px.shape[:2]
    for o in low_objs:
        uv = np.empty(len(o.data.loops) * 2, np.float32)
        o.data.uv_layers.active.data.foreach_get("uv", uv)
        uv = uv.reshape(-1, 3, 2).mean(1)
        got.append(px[np.clip((uv[:, 1] * h).astype(int), 0, h - 1), np.clip((uv[:, 0] * w).astype(int), 0, w - 1), :3])
    have = np.median(np.concatenate(got), 0)
    gain = want / have
    log("rock", have.round(3), "->", want, "gain", gain.round(2))
    px[:, :, :3] = np.clip(px[:, :, :3] * gain, 0, 1)
    return px


def material(key, folder, has_glow, strength):
    mat = bpy.data.materials.new("kit_" + key)
    mat.use_nodes = True
    mat.use_backface_culling = True                       # they are closed shapes: no need to draw their insides
    nt = mat.node_tree
    bsdf = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")

    def tex(kind, data):
        n = nt.nodes.new("ShaderNodeTexImage")
        n.image = bpy.data.images.load(os.path.join(folder, "%s_%s.jpg" % (key, kind)))
        n.image.name = "%s_%s" % (key, kind)
        if data:
            n.image.colorspace_settings.name = "Non-Color"
        return n
    nt.links.new(tex("basecolor", False).outputs["Color"], bsdf.inputs["Base Color"])
    sep = nt.nodes.new("ShaderNodeSeparateColor")
    nt.links.new(tex("orm", True).outputs["Color"], sep.inputs[0])
    nt.links.new(sep.outputs[1], bsdf.inputs["Roughness"])
    nt.links.new(sep.outputs[2], bsdf.inputs["Metallic"])
    nm = nt.nodes.new("ShaderNodeNormalMap")
    nt.links.new(tex("normal", True).outputs["Color"], nm.inputs["Color"])
    nt.links.new(nm.outputs["Normal"], bsdf.inputs["Normal"])
    if has_glow:
        nt.links.new(tex("glow", False).outputs["Color"], bsdf.inputs["Emission Color"])
        bsdf.inputs["Emission Strength"].default_value = strength
    return mat


def imports(folder, key):
    """How Godot takes the pictures in: at their full size, packed for the graphics card, with smaller copies for the
    distance. Godot fills in the rest of each file."""
    for kind, normal in (("basecolor", 2), ("normal", 1), ("orm", 2), ("glow", 2)):
        pic = os.path.join(folder, "%s_%s.jpg" % (key, kind))
        if not os.path.exists(pic) or os.path.exists(pic + ".import"):
            continue
        with open(pic + ".import", "w", encoding="utf-8", newline="\n") as f:
            f.write('[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[params]\n\ncompress/mode=2\n'
                    'compress/normal_map=%d\nmipmaps/generate=true\nprocess/size_limit=0\ndetect_3d/compress_to=0\n' % normal)


def gather(key):
    """The sheet's pieces as they came, in the order of its list."""
    cfg = SHEETS[key]
    found = split(os.path.join(SRC, cfg["src"] + " (meshopt).glb"), cfg.get("flip", True))
    for o in found:
        weld(o)
    found = sort_out(found, cfg)
    if len(found) != len(cfg["pieces"]):
        raise RuntimeError("%s: found %d pieces, expected %d" % (key, len(found), len(cfg["pieces"])))
    return found


def build(key, bake=True):
    t0 = time.time()
    cfg = SHEETS[key]
    workshop()
    found = gather(key)
    folder = os.path.join(OUT, key)
    os.makedirs(folder, exist_ok=True)
    src_mat = found[0].data.materials[0]
    colour, normal, orm = pictures(src_mat)
    pairs = []
    info = {}
    for o, p in zip(found, cfg["pieces"]):
        full = len(o.data.polygons)
        stand(o, p)
        o.name = p["name"] + "_full"
        how = p.get("straight", cfg.get("straight"))
        trued = true_up(o, p, how) if how else None
        if "rails" in p:
            long_parts(o, p)
        if p["base"] == "top":
            tread(o)
        low = lighten(o, p["tris"])
        low.name = low.data.name = p["name"]
        pairs.append((o, low))
        co = coords(low.data)
        lo, hi = co.min(0), co.max(0)
        # as Godot has it: x right, y up, z toward the camera
        info[p["name"]] = dict(base=p["base"], triangles=len(low.data.polygons), was=full,
                               size=[round(float(v), 2) for v in (hi - lo)[[0, 2, 1]]],
                               low=[round(float(v), 2) for v in (lo[0], lo[2], -hi[1])],
                               high=[round(float(v), 2) for v in (hi[0], hi[2], -lo[1])])
        if trued:
            info[p["name"]]["straightened"] = trued
    lows = [l for _, l in pairs]
    log(key, len(lows), "pieces ready, %.0f s" % (time.time() - t0))
    if bake:
        write(bake_normals(pairs, src_mat, key + "_bake"), os.path.join(folder, key + "_normal.jpg"), data=True)
        log(key, "relief drawn, %.0f s" % (time.time() - t0))
    else:
        enlarge(normal, os.path.join(folder, key + "_normal.jpg"))
    enlarge(orm, os.path.join(folder, key + "_orm.jpg"))
    spans, strength = GLOW.get(key, (None, 1.0))
    if spans or key == "cave_rock":
        px = read(colour)
        if key == "cave_rock":
            write(rock_colour(px, lows), os.path.join(folder, key + "_basecolor.jpg"))
        if spans:
            g, share = glow(px, spans)
            write(g, os.path.join(folder, key + "_glow.jpg"), quality=88)
            log(key, "glowing %.2f%% of the picture" % (share * 100))
        del px
    if key != "cave_rock":
        keep(colour, os.path.join(folder, key + "_basecolor.jpg"))
    mat = material(key, folder, bool(spans), strength)
    for high, low in pairs:
        low.data.materials.clear()
        low.data.materials.append(mat)
        bpy.data.objects.remove(high)
    sweep()
    remember()
    only(lows)
    bpy.ops.export_scene.gltf(filepath=os.path.join(folder, key + ".gltf"), export_format="GLTF_SEPARATE",
                              use_selection=True, use_active_scene=True, export_animations=False, export_yup=True, export_image_format="AUTO",
                              export_keep_originals=True)
    imports(folder, key)
    with open(os.path.join(folder, key + ".json"), "w", encoding="utf-8", newline="\n") as f:
        f.write("{\n" + ",\n".join(' "%s": %s' % (n, json.dumps(d)) for n, d in info.items()) + "\n}\n")
    log(key, "done: %d triangles (was %d), %.0f s" % (sum(d["triangles"] for d in info.values()),
                                                     sum(d["was"] for d in info.values()), time.time() - t0))
    return lows


if __name__ == "__main__" and "--" in sys.argv:
    args = [a for a in sys.argv[sys.argv.index("--") + 1:]]
    for k in args or list(SHEETS):
        build(k)
