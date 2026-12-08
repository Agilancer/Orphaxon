# The cave tunnel: three side-on cave models merged into one long tunnel with no seams, at the hero's scale, in one
# colour scheme, ending on a flat face at its left and its right so that it can be set against other pieces of the
# world. Run through Blender MCP:
#   G = {}; exec(open(r"F:/ORPHAXON/tools/blender/cave_tunnel.py", encoding="utf-8").read(), G); G["build_all"]()
#
# A source model is a slab about one unit wide: a rock floor, a back wall of columns, a rock ceiling, open toward -Y
# (the side the game's camera is on). The finished tunnel:
#   - is one mesh. Where two models meet they overlap by OVERLAP metres, both at the same cross-section. Each
#     model's rock tapers steeply away to nothing over its last TAPER metres, inside the other's rock; between the
#     two tapers both stand whole, and there the second model's surface, wherever it lies close to the first's, is
#     laid onto it (a hair under it before the middle of the overlap, a hair over it after). Then the two are fused
#     (a union). So where the two rocks are alike one surface runs on from model to model along a single line, and
#     where they differ one rock simply stands over the other, as rock does: no cut face, no gap, and nothing
#     stretched.
#   - runs from x = 0 to its length, in metres, with the line the hero walks on y = 0
#   - ends on a flat face at both ends, with the same cross-section at each: floor at z = 0, ceiling at
#     z = EDGE_CEIL, the rock's underside and top at EDGE_BOTTOM and EDGE_TOP, the rock's face toward the camera at
#     LIP_FLOOR and LIP_CEIL, and the cave's back wall BACK_END behind the walking line, so its right end fits its
#     own left end, or any other piece made to this shape
#   - is one colour scheme: the rock of the three models brought to one colour and brightness, and their lamps
#     (amber in some, blue in others) to one colour (LAMP)
#   - fades into the dark along its top (but at its two ends), so in the game the cave lies in darkness above and
#     the model's outline is never seen
#   - is closed behind by a dark backing
# and comes with a profile (floor and ceiling heights along its walking line) that the game builds its collision
# from. See assets/caves/README.md.
import json
import os

import bmesh
import bpy
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree

SRC = r"F:/ORPHAXON/assets/caves/source"
OUT = r"F:/ORPHAXON/assets/caves"
NAME = "tunnel"
# The models in their order along the tunnel. depth: the depth (source units) of the line the hero walks, where the
# model's floor ledge is open from end to end under a full-height mouth, clear of its columns (found with
# best_depth and by eye). cut: where its left and right ends are cut square: a place in source units, or a number
# of metres in from the end as it is (written ("trim", metres)). The first model loses 2.6 m: a pale slab and a
# slot behind it stood there, which read as a fault at the tunnel's end; from there on its cave has a back wall at
# every height. The others lose the half metre in which a model's end curls round.
PIECES = [
    {"name": "cave_b", "src": "cave_environment_2", "depth": -0.032, "cut": (("trim", 2.6), ("trim", 0.5))},
    {"name": "cave_a", "src": "cave_environment_1", "depth": -0.065, "cut": (("trim", 0.5), ("trim", 0.5))},
    {"name": "cave_c", "src": "cave_interior", "depth": -0.152, "cut": (-0.43, 0.41)},
]
SCALE = 34.0              # metres to a source unit: the cave's mouth comes out near three times the hero's height
TAPER = 1.4               # metres at an end that lies inside the next model over which its rock tapers away
WHOLE = 0.6               # metres between the two tapers, where both models stand whole
OVERLAP = 2.0 * TAPER + WHOLE     # metres by which a model runs into the next
THIN = 0.9                # how much of its thickness a model's rock has lost at such an end,
SINK = 1.6                # and how many metres its face toward the camera has drawn back
SKIN = 0.05               # metres the second model's surface is laid under, then over, the first's
NEAR = 0.35               # how close to the first's surface it must be to be laid onto it
EDGE_CEIL = 4.6           # metres from floor to ceiling at the tunnel's ends, and where two models meet
EDGE_BOTTOM = -3.2        # the rock's underside and its top there (near what the models have, so little is moved)
EDGE_TOP = 8.0
FADE_TOP = 1.6            # metres below the rock's upper outline over which it fades into the dark
FADE_KEEP = 4.0           # metres at each of the tunnel's own ends that do not fade (they stand against other pieces)
BACK_END = 1.7            # metres behind the walking line the cave's back wall stands at the tunnel's two ends
EDGE_ZONE = 5.5           # metres over which a model is eased from its own shape to that cross-section
LIP_FLOOR = -1.3          # metres toward the camera the floor's rock face stands there (near where the models'
LIP_CEIL = -0.9           # own faces stand, so little is moved), and the ceiling's
LIP_MOVE = (-4.0, 2.5)    # the most a face is drawn out, or pushed in, to reach them
REAR = 9.0                # metres behind the walking line past which a model's rock is out of sight, and cut away
DARK = (0.012, 0.011, 0.014)   # the dark behind the rock
FACES = 38000             # triangles each model is brought down to before they are fused
TEX = 4096                # pixels across a model's colour picture (its surface relief is half that)
STEP = 0.34               # metres between the points of the profile
LAMP = "blue"             # the one colour of the tunnel's lamps: "blue" or "amber" (the models have both)
LAMP_SPREAD = 0.5         # how much of the lamps' own play of hue is kept round that colour


def _bvh(obj):
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    bm.transform(obj.matrix_world)
    tree = BVHTree.FromBMesh(bm)
    return tree, bm


def gap(tree, x, y, top=500.0):
    """The cave's mouth on the vertical line at (x, y): the widest stretch of air between rock above and rock
    below. Returns (floor, ceiling) or None."""
    z = top
    hits = []
    while len(hits) < 24:
        loc, nor, idx, dist = tree.ray_cast(Vector((x, y, z)), Vector((0, 0, -1)))
        if loc is None:
            break
        hits.append((loc.z, nor.z))
        z = loc.z - 1e-5
    best = None
    for i in range(len(hits) - 1):
        # air lies between a face looking down (the underside of rock) and the next face looking up
        if hits[i][1] < 0.0 and hits[i + 1][1] > 0.0:
            h = hits[i][0] - hits[i + 1][0]
            if best is None or h > best[1] - best[0]:
                best = (hits[i + 1][0], hits[i][0])
    return best


def profile(obj, y, x0, x1, n):
    tree, bm = _bvh(obj)
    xs = np.linspace(x0, x1, n)
    out = []
    for x in xs:
        g = gap(tree, float(x), y)
        out.append((float(x), g[0] if g else float("nan"), g[1] if g else float("nan")))
    bm.free()
    return np.array(out)


def best_depth(obj):
    """The depth to walk at: where the mouth is open along the whole model and tallest at its lowest."""
    bb = [obj.matrix_world @ Vector(c) for c in obj.bound_box]
    x0 = min(p.x for p in bb)
    x1 = max(p.x for p in bb)
    y0 = min(p.y for p in bb)
    y1 = max(p.y for p in bb)
    best = None
    for y in np.linspace(y0 + 0.01, y1 - 0.01, 28):
        p = profile(obj, float(y), x0 + 0.01, x1 - 0.01, 41)
        clear = p[:, 2] - p[:, 1]
        ok = np.isfinite(clear) & (clear > 0.05)
        if ok.mean() < 0.95:
            continue
        score = float(np.percentile(clear[ok], 10))
        if best is None or score > best[1]:
            best = (float(y), score)
    return best


def load(cfg):
    src = cfg["name"] + "_src"
    if src in bpy.data.objects:
        return bpy.data.objects[src]
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath="%s/%s.glb" % (SRC, cfg["src"]))
    o = [x for x in bpy.data.objects if x not in before and x.type == 'MESH'][0]
    o.name = src
    return o


FADE_W = {}               # model name -> how far each of its points has faded into the dark (fade_weights)


def fade_weights(o, co, width, outer):
    """How far each point of a model fades into the dark: fully at the rock's upper outline (as the camera sees it:
    the highest of the rock that stands toward it) and above, not at all FADE_TOP below it. The tunnel's own ends
    are left as they are: they stand against other pieces. (Its underside is not faded: under the floor the
    camera sees rock all the way down, the rock behind showing where the rock in front is thin, and darkening
    that cuts black bites out of it.)"""
    n = int(width / 0.3)
    p = profile(o, 0.0, 0.3, width - 0.3, n)
    good = np.isfinite(p[:, 1]) & (p[:, 2] - p[:, 1] > 1.5)
    ce = np.interp(co[:, 0], p[good, 0], p[good, 2])
    bins = np.clip((co[:, 0] / 0.5).astype(int), 0, int(width / 0.5))
    count = bins.max() + 1
    hi = np.full(count, -1e9)
    face = co[:, 1] < 0.0
    np.maximum.at(hi, bins[face], co[face, 2])
    hi = np.where(hi < -1e8, EDGE_TOP, hi)
    kernel = np.ones(7) / 7.0
    hi = np.convolve(np.pad(hi, 3, mode="edge"), kernel, mode="valid")
    centres = (np.arange(count) + 0.5) * 0.5
    top = np.interp(co[:, 0], centres, hi)
    z = co[:, 2]
    start = np.maximum(top - FADE_TOP, ce + 0.4)
    wgt = np.clip((z - start) / np.maximum(top - start, 0.25), 0.0, 1.0)
    wgt = wgt * wgt * (3.0 - 2.0 * wgt)
    for is_outer, d in ((outer[0], co[:, 0]), (outer[1], width - co[:, 0])):
        if is_outer:
            k = np.clip(d / FADE_KEEP - 0.25, 0.0, 1.0)
            wgt = wgt * k * k * (3.0 - 2.0 * k)
    return wgt


def _weight(d, hold):
    """How fully a model is held to the shared cross-section d metres from its end: wholly for `hold` metres (the
    stretch that lies inside its neighbour), then easing off over EDGE_ZONE."""
    t = np.clip((d - hold) / EDGE_ZONE, 0.0, 1.0)
    return 1.0 - t * t * (3.0 - 2.0 * t)


def _close(bm, edges, uv):
    """Closes a cut, and gives the closing faces the rock's colour from the surface beside them."""
    caps = bmesh.ops.holes_fill(bm, edges=edges, sides=0)["faces"]
    capset = set(caps)
    for f in caps:
        for l in f.loops:
            for other in l.vert.link_loops:
                if other.face not in capset:
                    l[uv].uv = other[uv].uv
                    break


def make(index):
    """One model made ready to be fused: scaled, on the walking line, and brought to the shared cross-section at
    both ends. Its left end is at x = 0."""
    cfg = PIECES[index]
    name = cfg["name"]
    src = load(cfg)
    old = bpy.data.objects.get(name)
    if old:
        bpy.data.objects.remove(old)
    o = src.copy()
    o.data = src.data.copy()
    o.name = name
    bpy.context.scene.collection.objects.link(o)
    o.hide_set(False)
    o.location = (0, 0, 0)
    bpy.context.view_layer.update()
    me = o.data
    # an end that is the tunnel's own is `outer`; the others lie inside the next model
    outer = (index == 0, index == len(PIECES) - 1)
    hold = [0.0 if outer[0] else OVERLAP, 0.0 if outer[1] else OVERLAP]
    co = np.empty(len(me.vertices) * 3)
    me.vertices.foreach_get("co", co)
    co = co.reshape(-1, 3)
    lo, hi = co[:, 0].min(), co[:, 0].max()
    cut = [lo, hi]
    cuts = [False, False]
    for side in (0, 1):
        c = cfg["cut"][side]
        if isinstance(c, tuple):
            cut[side] = lo + c[1] / SCALE if side == 0 else hi - c[1] / SCALE
            cuts[side] = True
        elif c is not None:
            cut[side] = c
            cuts[side] = True

    # 1. lighter (first, so that the flat ends cut next stay flat). The model comes split along the seams of its
    #    picture; it is welded whole first, or making it lighter tears it open along them
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=1e-6)
    bm.to_mesh(me)
    bm.free()
    me.update()
    rear = cfg["depth"] + REAR / SCALE
    kept = float(((co[:, 0] >= cut[0]) & (co[:, 0] <= cut[1]) & (co[:, 1] < rear)).mean())
    bpy.context.view_layer.objects.active = o
    for other in bpy.context.selected_objects:
        other.select_set(False)
    o.select_set(True)
    m = o.modifiers.new("lighter", 'DECIMATE')
    m.ratio = min(1.0, FACES / max(1.0, len(me.polygons) * kept))
    bpy.ops.object.modifier_apply(modifier=m.name)
    me = o.data

    # 2. its ends cut square where they are to be, and what lies too far behind to be seen cut away; every cut is
    #    closed, so the model stays one solid (the fusing needs solids)
    bm = bmesh.new()
    bm.from_mesh(me)
    uv = bm.loops.layers.uv.active
    planes = []
    if cuts[0]:
        planes.append(((cut[0], 0, 0), (-1.0, 0, 0)))
    if cuts[1]:
        planes.append(((cut[1], 0, 0), (1.0, 0, 0)))
    planes.append(((0, rear, 0), (0, 1.0, 0)))
    for pco, pno in planes:
        geom = bm.verts[:] + bm.edges[:] + bm.faces[:]
        res = bmesh.ops.bisect_plane(bm, geom=geom, plane_co=pco, plane_no=pno, clear_outer=True)
        _close(bm, [e for e in res["geom_cut"] if isinstance(e, bmesh.types.BMEdge)], uv)
    bm.to_mesh(me)
    bm.free()
    me.update()
    co = np.empty(len(me.vertices) * 3)
    me.vertices.foreach_get("co", co)
    co = co.reshape(-1, 3)

    # 3. the walking line onto y = 0, the model from x = 0, in metres
    x0 = co[:, 0].min()
    width = (co[:, 0].max() - x0) * SCALE
    co[:, 0] = (co[:, 0] - x0) * SCALE
    co[:, 1] = (co[:, 1] - cfg["depth"]) * SCALE
    co[:, 2] *= SCALE
    me.vertices.foreach_set("co", co.ravel())
    me.update()
    dist = [co[:, 0], width - co[:, 0]]          # metres from each end

    def band(side, p):
        """The profile's points that speak for an end: its first metre, or the stretch that will overlap."""
        d = p[:, 0] if side == 0 else width - p[:, 0]
        return (d < max(1.2, hold[side] + 0.5)) & (d > (0.0 if hold[side] == 0.0 else 0.6))

    # 4. levelled: its two ends' floors brought to one height, and that height to zero
    n = int(width / 0.3)
    p = profile(o, 0.0, 0.3, width - 0.3, n)
    fl = float(np.nanmedian(p[band(0, p), 1]))
    fr = float(np.nanmedian(p[band(1, p), 1]))
    co[:, 2] -= fl + (fr - fl) * co[:, 0] / width
    me.vertices.foreach_set("co", co.ravel())
    me.update()

    # 5. brought to the shared cross-section at each end: floor to 0, ceiling to EDGE_CEIL, the rock's underside and
    #    top to EDGE_BOTTOM and EDGE_TOP, everything between carried along
    p = profile(o, 0.0, 0.3, width - 0.3, n)
    for side in (0, 1):
        b = band(side, p)
        f_e = float(np.nanmedian(p[b, 1]))
        c_e = float(np.nanmedian(p[b, 2]))
        d = dist[side]
        near = (d < max(0.3, hold[side])) & (d >= (0.0 if hold[side] == 0.0 else 0.8))
        b_e = min(float(co[near, 2].min()), f_e - 0.5)
        t_e = max(float(co[near, 2].max()), c_e + 0.5)
        z = co[:, 2]
        zc = np.clip(z, b_e, t_e)
        shift = np.interp(zc, [b_e, f_e, c_e, t_e], [EDGE_BOTTOM, 0.0, EDGE_CEIL, EDGE_TOP]) - zc
        co[:, 2] = z + _weight(d, hold[side]) * shift
    me.vertices.foreach_set("co", co.ravel())
    me.update()

    # 6. the rock's face toward the camera, under the floor and over the ceiling, brought to the same depths at
    #    each end. The face is drawn out (or pushed in) whole, and the rock for FADE metres behind it is stretched
    #    to follow; between floor and ceiling nothing moves, so the walking line stays clear.
    FADE = 3.0
    below = [(float(z), LIP_FLOOR) for z in np.linspace(EDGE_BOTTOM + 0.3, -0.3, 6)]
    above = [(float(z), LIP_CEIL) for z in np.linspace(EDGE_CEIL + 0.3, EDGE_TOP - 0.3, 6)]
    for side in (0, 1):
        at = 0.25 if hold[side] == 0.0 else hold[side] * 0.6
        x = at if side == 0 else width - at
        tree, bm = _bvh(o)
        rows = [(0.6, 0.0, 0.0), (EDGE_CEIL - 0.6, 0.0, 0.0)]
        for z, want in below + above:
            hit = tree.ray_cast(Vector((x, -80.0, z)), Vector((0, 1, 0)))[0]
            if hit is not None:
                rows.append((z, float(np.clip(want - hit.y, *LIP_MOVE)), hit.y))
        bm.free()
        rows.sort()
        zs = [r[0] for r in rows]
        face = np.interp(co[:, 2], zs, [r[2] for r in rows])
        front = np.clip((face + FADE - co[:, 1]) / FADE, 0.0, 1.0)
        co[:, 1] += _weight(dist[side], hold[side]) * np.interp(co[:, 2], zs, [r[1] for r in rows]) * front
    me.vertices.foreach_set("co", co.ravel())
    me.update()

    # 7. at an end that is the tunnel's own, the cave's back wall is drawn in to BACK_END behind the walking line:
    #    the cave closes to the same depth at both ends, whatever stands against them
    NEAR = 0.4
    for side in (0, 1):
        if hold[side] != 0.0:
            continue
        x = 0.25 if side == 0 else width - 0.25
        tree, bm = _bvh(o)
        zs = []
        ks = []
        for z in np.linspace(0.35, EDGE_CEIL - 0.35, 9):
            hit = tree.ray_cast(Vector((x, NEAR, float(z))), Vector((0, 1, 0)))[0]
            deep = hit.y if hit is not None else REAR
            zs.append(float(z))
            ks.append(min(1.0, (BACK_END - NEAR) / max(deep - NEAR, 0.1)))
        bm.free()
        k = np.interp(co[:, 2], zs, ks)
        wgt = _weight(dist[side], 0.0)
        behind = co[:, 1] > NEAR
        co[behind, 1] = NEAR + (co[behind, 1] - NEAR) * (1.0 + wgt[behind] * (k[behind] - 1.0))
    me.vertices.foreach_set("co", co.ravel())
    me.update()

    FADE_W[name] = fade_weights(o, co, width, outer)        # from its shape as it is seen, before its ends taper

    # 8. toward an end that lies inside the next model, the rock tapers away about its own middle (the cave within
    #    it widening, its outside drawing in, its face toward the camera drawing back) until almost nothing of it
    #    is left at the end: there it lies wholly inside the other model's rock. Measured round the walking line,
    #    in the plane across the tunnel.
    AXIS = (0.0, 2.3)
    angs = np.linspace(-np.pi, np.pi, 72, endpoint=False)
    for side in (0, 1):
        if hold[side] == 0.0:
            continue
        x = TAPER if side == 0 else width - TAPER
        tree, bm = _bvh(o)
        mids = []
        for a in angs:
            d = Vector((0.0, float(np.cos(a)), float(np.sin(a))))
            org = Vector((x, AXIS[0], AXIS[1]))
            first = tree.ray_cast(org, d)
            last = tree.ray_cast(org + d * 60.0, -d)
            if first[0] is None or last[0] is None:
                mids.append(np.nan)                 # the open side, toward the camera
            else:
                mids.append((first[3] + 60.0 - last[3]) * 0.5)
        bm.free()
        mids = np.array(mids)
        good = np.isfinite(mids)
        mids = np.interp(angs, angs[good], mids[good], period=2.0 * np.pi)
        dy = co[:, 1] - AXIS[0]
        dz = co[:, 2] - AXIS[1]
        r = np.maximum(np.hypot(dy, dz), 1e-6)
        mid = np.interp(np.arctan2(dz, dy), angs, mids, period=2.0 * np.pi)
        t = np.clip(1.0 - dist[side] / TAPER, 0.0, 1.0)
        t = t * t * (3.0 - 2.0 * t)
        k = (mid + (r - mid) * (1.0 - THIN * t)) / r
        co[:, 1] = AXIS[0] + dy * k
        co[:, 2] = AXIS[1] + dz * k
        # and what of it stands toward the camera (the lip of the floor, the lip of the ceiling) draws back and
        # away from the cave's mouth, into the body of the rock
        fore = t * np.clip((2.0 - co[:, 1]) / 2.0, 0.0, 1.0)
        co[:, 2] += fore * SINK * 0.5 * np.where(co[:, 2] > AXIS[1], 1.0, -1.0)
        co[:, 1] += fore * SINK
        # and what of it stands behind the cave (its back wall) draws away to the rear, out of the other model's
        # chamber
        rear = t * np.clip(co[:, 1] - 1.0, 0.0, 1.0)
        co[:, 1] += rear * np.maximum(REAR - 0.3 - co[:, 1], 0.0)
    me.vertices.foreach_set("co", co.ravel())
    me.update()
    o["width"] = width
    o["outer_left"] = outer[0]
    o["outer_right"] = outer[1]
    o["hold_left"] = hold[0]
    o["hold_right"] = hold[1]
    return o


# ---- one colour scheme -------------------------------------------------------------------------------------------------

def _basecolor(mat):
    for n in mat.node_tree.nodes:
        if n.type == 'TEX_IMAGE' and n.image and "basecolor" in n.image.name.lower():
            return n.image
    return None


def _read(img):
    px = np.empty(img.size[0] * img.size[1] * 4, dtype=np.float32)
    img.pixels.foreach_get(px)
    return px.reshape(-1, 4)


def _outside(o, w, h):
    """Where, in the model's picture, its outer rock is drawn: the faces under the floor and over the ceiling that
    look toward the camera. Returns pixel numbers, and how far along the model each is."""
    me = o.data
    uv = me.uv_layers.active.data
    out = []
    xs = []
    for f in me.polygons:
        if f.material_index != 0 or f.normal.y > -0.5 or f.center.y > -0.5:
            continue
        us = [uv[i].uv for i in f.loop_indices]
        cu = sum(q.x for q in us) / len(us)
        cv = sum(q.y for q in us) / len(us)
        out.append((int(cv * h) % h) * w + int(cu * w) % w)
        xs.append(f.center.x)
        for q in us:
            # and a point toward each corner
            out.append((int((cv * 0.5 + q.y * 0.5) * h) % h) * w + int((cu * 0.5 + q.x * 0.5) * w) % w)
            xs.append(f.center.x)
    return np.array(out, dtype=np.int64), np.array(xs)


LUM = np.array([0.299, 0.587, 0.114], dtype=np.float32)


def paint(o, px, w, h, weight, change):
    """Changes a model's picture face by face: `weight` gives every vertex a strength from 0 to 1, and wherever a
    face has any, `change(colours, strengths)` is given that face's pixels (and those a couple of pixels past its
    edge, into the margin round it) and returns their new colours."""
    me = o.data
    me.calc_loop_triangles()
    uv = me.uv_layers.active.data
    img = px.reshape(h, w, 4)
    done = np.zeros((h, w), dtype=bool)
    for t in me.loop_triangles:
        if me.polygons[t.polygon_index].material_index != 0:
            continue
        wt = weight[list(t.vertices)]
        if wt.max() <= 0.0:
            continue
        q = np.array([(uv[i].uv.x * w, uv[i].uv.y * h) for i in t.loops])
        x0 = max(int(np.floor(q[:, 0].min())) - 2, 0)
        x1 = min(int(np.ceil(q[:, 0].max())) + 2, w - 1)
        y0 = max(int(np.floor(q[:, 1].min())) - 2, 0)
        y1 = min(int(np.ceil(q[:, 1].max())) + 2, h - 1)
        if x1 <= x0 or y1 <= y0 or (x1 - x0) * (y1 - y0) > 400000:
            continue
        gx, gy = np.meshgrid(np.arange(x0, x1 + 1) + 0.5, np.arange(y0, y1 + 1) + 0.5)
        a, b, c = q
        det = (b[1] - c[1]) * (a[0] - c[0]) + (c[0] - b[0]) * (a[1] - c[1])
        if abs(det) < 1e-9:
            continue
        l0 = ((b[1] - c[1]) * (gx - c[0]) + (c[0] - b[0]) * (gy - c[1])) / det
        l1 = ((c[1] - a[1]) * (gx - c[0]) + (a[0] - c[0]) * (gy - c[1])) / det
        l2 = 1.0 - l0 - l1
        tol = 2.0 / max(np.sqrt(abs(det)), 1.0)
        inside = (l0 >= -tol) & (l1 >= -tol) & (l2 >= -tol) & ~done[y0:y1 + 1, x0:x1 + 1]
        if not inside.any():
            continue
        ww = np.clip(l0 * wt[0] + l1 * wt[1] + l2 * wt[2], 0.0, 1.0)[inside]
        block = img[y0:y1 + 1, x0:x1 + 1, :3]
        block[inside] = np.clip(change(block[inside], ww), 0.0, 1.0)
        done[y0:y1 + 1, x0:x1 + 1] |= inside


def blend_ends(o, px, w, h, rock):
    """Toward each end of a model its picture is brought to the common rock: its colour and brightness, with a
    lamp's light on it turned well down, fully over the stretch that lies inside its neighbour (or at the very end,
    where the end is the tunnel's own) and easing off over EDGE_ZONE. So the rock of two models is one rock where
    they run together, and the tunnel's ends are plain rock."""
    width = float(o["width"])
    hold = (float(o["hold_left"]), float(o["hold_right"]))
    idx, xs = _outside(o, w, h)
    vx = np.array([v.co.x for v in o.data.vertices])
    rock = np.array(rock)
    rock_lum = float(rock @ LUM)
    gains = []
    for side in (0, 1):
        d = xs if side == 0 else width - xs
        near = idx[d < hold[side] + 4.0]
        near = near[px[near, :3].sum(axis=1) > 0.06]
        local = np.median(px[near, :3], axis=0) if len(near) > 50 else rock
        gain = np.log(np.clip(rock / np.maximum(local, 1e-3), 0.6, 1.7))
        gains.append(gain)

        def change(c, ww, gain=gain):
            c = c * np.exp(ww[:, None] * gain[None, :])
            # what is brighter than the rock is brought part of the way down to it, and its colour part of the
            # way to the rock's: the rock keeps its grain
            lum = c @ LUM
            calm = rock_lum + np.minimum(lum - rock_lum, 0.0) + np.maximum(lum - rock_lum, 0.0) * 0.6
            grey = rock[None, :] * (calm / rock_lum)[:, None]
            tint = c * (calm / np.maximum(lum, 1e-4))[:, None]
            return c + ww[:, None] * ((grey * 0.35 + tint * 0.65) - c)

        dd = vx if side == 0 else width - vx
        paint(o, px, w, h, np.where(dd < hold[side] + EDGE_ZONE, _weight(dd, hold[side]), 0.0), change)
    return [np.round(np.exp(g), 2).tolist() for g in gains]


def fade_outline(o, px, w, h):
    """The rock fades into the dark toward its upper outline (fade_weights), so the cave lies in darkness above
    and the model's outline is not seen against it."""
    paint(o, px, w, h, FADE_W[o.name], lambda c, ww: c * (1.0 - 0.97 * ww)[:, None])


def match_colours(objs, strength=0.85):
    """One colour scheme for the models that make the tunnel.

    The rock: the outer rock of every model (the faces round the cave's mouth) is brought to the same colour and
    brightness, exactly, and each picture's contrast and strength of colour most of the way to the models' average;
    toward a model's ends its rock is brought to that colour whatever is lit there (blend_ends).

    The lamps: the models are lit amber in places and blue in others. Every strongly coloured part of every picture
    is turned to the one colour LAMP names: its colour is measured from the rock's own grey, what lies on the far
    side of grey from the lamp colour is folded over onto its side, and the play of hue across it is kept at
    LAMP_SPREAD of what it was. How bright and how strong the light is does not change.

    Returns the rock's colour."""
    lum = np.array([0.299, 0.587, 0.114], dtype=np.float32)
    data = []
    lobes = {"blue": np.zeros(2), "amber": np.zeros(2)}
    for o in objs:
        img = _basecolor(o.data.materials[0])
        img.reload()                      # the picture as it came, however often this is run
        if img.size[0] > TEX:
            img.scale(TEX, TEX)
        px = _read(img)
        y = px[:, :3] @ lum
        cb = px[:, 2] - y
        cr = px[:, 0] - y
        used = y > 0.02                   # not the black between the picture's islands
        rock = _outside(o, img.size[0], img.size[1])[0]
        rock = rock[used[rock]]
        # the middle of the rock's colours and the width of their middle two thirds: a lamp's glow on part of the
        # rock does not pull these about
        my, mcb, mcr = float(np.median(y[rock])), float(np.median(cb[rock])), float(np.median(cr[rock]))
        sy = float(np.percentile(y[rock], 84) - np.percentile(y[rock], 16)) * 0.5
        # the lamps' colours, from grey: blue lies toward +cb, amber toward +cr
        a = cb[::7] - mcb
        b = cr[::7] - mcr
        strong = used[::7] & (np.hypot(a, b) > 0.1)
        for key, pick in (("blue", strong & (a > 0.0) & (b < 0.0)), ("amber", strong & (a < 0.0) & (b > 0.0))):
            lobes[key] += np.array([a[pick].sum(), b[pick].sum()])
        data.append([o, img, px, y, cb, cr, used, my, mcb, mcr, sy])
    toward = lobes[LAMP] / np.linalg.norm(lobes[LAMP])
    across = np.array([-toward[1], toward[0]])
    for d in data:
        o, img, px, y, cb, cr, used, my, mcb, mcr, sy = d
        a = cb - mcb
        b = cr - mcr
        mag = np.hypot(a, b)
        t = np.clip((mag - 0.03) / 0.07, 0.0, 1.0)
        wgt = t * t * (3.0 - 2.0 * t)          # the rock's own faint tints are left alone
        along = a * toward[0] + b * toward[1]
        side = a * across[0] + b * across[1]
        na = np.abs(along) * toward[0] + side * LAMP_SPREAD * across[0]
        nb = np.abs(along) * toward[1] + side * LAMP_SPREAD * across[1]
        cb = mcb + a + wgt * (na - a)
        cr = mcr + b + wgt * (nb - b)
        d[4], d[5] = cb, cr
        d.append(float(np.sqrt(((cb[used] - mcb) ** 2 + (cr[used] - mcr) ** 2).mean())))
    ty, tcb, tcr, tsy, tsc = np.mean(np.array([[d[7], d[8], d[9], d[10], d[11]] for d in data]), axis=0)
    r0 = ty + tcr
    b0 = ty + tcb
    colour = [float(r0), float((ty - 0.299 * r0 - 0.114 * b0) / 0.587), float(b0)]
    for o, img, px, y, cb, cr, used, my, mcb, mcr, sy, sc in data:
        gy = 1.0 + strength * (tsy / max(sy, 1e-4) - 1.0)
        gc = 1.0 + strength * (tsc / max(sc, 1e-4) - 1.0)
        y2 = (y - my) * gy + ty
        cb2 = (cb - mcb) * gc + tcb
        cr2 = (cr - mcr) * gc + tcr
        r = cr2 + y2
        b = cb2 + y2
        g = (y2 - 0.299 * r - 0.114 * b) / 0.587
        for i, c in enumerate((r, g, b)):
            px[:, i] = np.where(used, np.clip(c, 0.0, 1.0), px[:, i])
        print(o.name, "ends tinted by", blend_ends(o, px, img.size[0], img.size[1], colour))
        fade_outline(o, px, img.size[0], img.size[1])
        img.pixels.foreach_set(px.ravel())
        img.update()
        img.gl_free()
    return [round(v, 3) for v in colour]


# ---- fused -------------------------------------------------------------------------------------------------------------

def lay_onto(base, other, x0):
    """Where both models stand whole (the middle of the overlap that begins at x0), every point of `other` that is
    within NEAR of base's surface is laid onto it: SKIN under that surface before the middle, SKIN over it after,
    the less so the further from it the point was. Rock that is nearly the same in both then crosses along one
    line, at a shallow angle, and does not shred; what stands clear of base (a crystal, a column) keeps its own
    shape."""
    bm = bmesh.new()
    bm.from_mesh(base.data)
    out = 1.0 if bm.calc_volume(signed=True) > 0.0 else -1.0       # which way base's faces look: out of the rock
    tree = BVHTree.FromBMesh(bm)
    me = other.data
    co = np.empty(len(me.vertices) * 3)
    me.vertices.foreach_get("co", co)
    co = co.reshape(-1, 3)
    mid = x0 + OVERLAP * 0.5
    for i in np.nonzero(co[:, 0] < x0 + OVERLAP)[0]:
        loc, nor, idx, dist = tree.find_nearest(Vector(co[i]), NEAR)
        if loc is None:
            continue
        t = 1.0 - dist / NEAR
        hold = t * t * (3.0 - 2.0 * t)
        skin = SKIN * min(max((co[i, 0] - mid) / 0.15, -1.0), 1.0)
        on = np.array(loc + nor * (out * skin))
        co[i] = on * hold + co[i] * (1.0 - hold)
    me.vertices.foreach_set("co", co.ravel())
    me.update()
    bm.free()


def fuse(objs):
    """Stands the models end to end, each OVERLAP metres into the one before, lays each one's start onto the one
    before where they are alike (lay_onto) and fuses them into one mesh: one closed surface, with nothing hidden
    inside. Returns the tunnel."""
    x = 0.0
    for o in objs:
        o.location = (0, 0, 0)
        co = np.empty(len(o.data.vertices) * 3)
        o.data.vertices.foreach_get("co", co)
        co = co.reshape(-1, 3)
        co[:, 0] += x
        o.data.vertices.foreach_set("co", co.ravel())
        o.data.update()
        o["x0"] = x
        x += float(o["width"]) - OVERLAP
    total = x + OVERLAP
    base = objs[0]
    old = bpy.data.objects.get(NAME)
    if old and old not in objs:
        bpy.data.objects.remove(old)
    bpy.context.view_layer.update()
    for other in objs[1:]:
        lay_onto(base, other, float(other["x0"]))
        for q in bpy.context.selected_objects:
            q.select_set(False)
        base.select_set(True)
        bpy.context.view_layer.objects.active = base
        m = base.modifiers.new("fuse", 'BOOLEAN')
        m.operation = 'UNION'
        m.object = other
        # the models are whole solids (make sees to it), which is what this solver wants; the "exact" one loses a
        # model here
        solvers = [i.identifier for i in bpy.types.BooleanModifier.bl_rna.properties["solver"].enum_items]
        m.solver = 'MANIFOLD' if 'MANIFOLD' in solvers else 'FLOAT'
        m.material_mode = 'TRANSFER'
        bpy.ops.object.modifier_apply(modifier=m.name)
        bpy.data.objects.remove(other)
    # crumbs the fusing leaves loose (a few faces cut off inside the overlap) go
    bm = bmesh.new()
    bm.from_mesh(base.data)
    seen = set()
    crumbs = []
    for v in bm.verts:
        if v in seen:
            continue
        part = [v]
        seen.add(v)
        i = 0
        while i < len(part):
            for e in part[i].link_edges:
                w = e.other_vert(part[i])
                if w not in seen:
                    seen.add(w)
                    part.append(w)
            i += 1
        if len(part) < 200:
            crumbs += part
    if crumbs:
        bmesh.ops.delete(bm, geom=crumbs, context='VERTS')
    # and the splinters it leaves along the line two surfaces cross on (faces of no width, points doubled)
    # (kept only if it leaves the surface whole)
    bm.to_mesh(base.data)
    odd = sum(1 for e in bm.edges if not e.is_manifold)
    bmesh.ops.dissolve_degenerate(bm, edges=bm.edges[:], dist=0.0005)
    if sum(1 for e in bm.edges if not e.is_manifold) > odd:
        bm.free()
        bm = bmesh.new()
        bm.from_mesh(base.data)
    for f in bm.faces:
        f.smooth = True
    bm.to_mesh(base.data)
    bm.free()
    base.data.update()
    xs = np.empty(len(base.data.vertices) * 3)
    base.data.vertices.foreach_get("co", xs)
    xs = xs.reshape(-1, 3)[:, 0]
    assert xs.min() > -0.01 and xs.max() > total - 0.01, "the fusing lost a model: %.1f..%.1f of %.1f" % (xs.min(), xs.max(), total)
    base.name = NAME
    base["width"] = total
    return base


def name_parts(o, objs_names):
    old = bpy.data.meshes.get(NAME)
    if old is not None and old is not o.data:
        old.name = NAME + "_old"
    o.data.name = NAME
    for mat, n in zip(o.data.materials, objs_names):
        mat.name = "cave_rock_" + n.split("_")[-1]


def backing(o):
    """The dark behind: one face the size of the tunnel, so that nothing shows through where a cave runs on out of
    sight."""
    me = o.data
    dark = bpy.data.materials.get("cave_dark")
    if dark is None:
        dark = bpy.data.materials.new("cave_dark")
        dark.use_nodes = True
        bsdf = next(n for n in dark.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
        bsdf.inputs["Base Color"].default_value = (*DARK, 1.0)
        bsdf.inputs["Roughness"].default_value = 1.0
    if dark.name not in [mm.name for mm in me.materials]:
        me.materials.append(dark)
    slot = [mm.name for mm in me.materials].index(dark.name)
    co = np.empty(len(me.vertices) * 3)
    me.vertices.foreach_get("co", co)
    co = co.reshape(-1, 3)
    width = float(o["width"])
    yb = float(co[:, 1].max()) - 0.05
    z0 = float(co[:, 2].min())
    z1 = float(co[:, 2].max())
    bm = bmesh.new()
    bm.from_mesh(me)
    vs = [bm.verts.new(c) for c in ((0.0, yb, z0), (0.0, yb, z1), (width, yb, z1), (width, yb, z0))]
    f = bm.faces.new(vs)
    f.material_index = slot
    f.normal_update()
    if f.normal.y > 0.0:
        f.normal_flip()
    bm.to_mesh(me)
    bm.free()
    me.update()


def info(o):
    """The tunnel's profile along its walking line, for the game."""
    width = float(o["width"])
    n = int(round(width / STEP)) + 1
    p = profile(o, 0.0, 0.05, width - 0.05, n)
    fl = p[:, 1]
    ce = p[:, 2]
    # where a column or a spike fills the line (or the rock's surface is too broken to read), carry the nearest
    # open heights across
    good = np.isfinite(fl) & (ce - fl > 1.5)
    idx = np.arange(len(fl))
    fl = np.interp(idx, idx[good], fl[good])
    ce = np.interp(idx, idx[good], ce[good])
    fl[0] = fl[-1] = 0.0
    ce[0] = ce[-1] = EDGE_CEIL
    co = np.empty(len(o.data.vertices) * 3)
    o.data.vertices.foreach_get("co", co)
    co = co.reshape(-1, 3)
    return {"width": round(width, 3), "read": int(good.sum()), "of": int(len(good)),
            "bottom": round(float(co[:, 2].min()), 2), "top": round(float(co[:, 2].max()), 2),
            "front": round(float(-co[:, 1].min()), 2), "back": round(float(co[:, 1].max()), 2),
            "floor": [round(float(v), 3) for v in fl], "ceiling": [round(float(v), 3) for v in ce]}


def check(o):
    """What a properly fused tunnel is: one connected solid with no open edge (but the backing's), flat at both
    ends."""
    bm = bmesh.new()
    bm.from_mesh(o.data)
    slot_dark = [mm.name for mm in o.data.materials].index("cave_dark") if "cave_dark" in [mm.name for mm in o.data.materials] else -1
    open_edges = sum(1 for e in bm.edges if e.is_boundary and not all(f.material_index == slot_dark for f in e.link_faces))
    odd = sum(1 for e in bm.edges if not e.is_manifold and not e.is_boundary)
    seen = set()
    parts = []
    for v in bm.verts:
        if v.index in seen:
            continue
        stack = [v]
        seen.add(v.index)
        count = 0
        while stack:
            q = stack.pop()
            count += 1
            for e in q.link_edges:
                w = e.other_vert(q)
                if w.index not in seen:
                    seen.add(w.index)
                    stack.append(w)
        parts.append(count)
    width = float(o["width"])
    xs = np.array([v.co.x for v in bm.verts])
    out = {"faces": len(bm.faces), "open_edges": open_edges, "odd_edges": odd, "parts": sorted(parts, reverse=True)[:6],
           "x": (round(float(xs.min()), 3), round(float(xs.max()), 3)), "width": round(width, 3),
           "verts_on_left_face": int((xs < 1e-4).sum()), "verts_on_right_face": int((xs > width - 1e-4).sum())}
    bm.free()
    return out


# ---- everything --------------------------------------------------------------------------------------------------------

def export(o):
    """Writes the tunnel as a GLB: its colour pictures at TEX pixels, their surface relief at half that, and no
    roughness pictures (the rock is matt all over, and a phone has the memory for only so many pictures)."""
    cut = []
    for mat in o.data.materials:
        if _basecolor(mat) is None:
            continue
        tree = mat.node_tree
        bsdf = next(n for n in tree.nodes if n.type == "BSDF_PRINCIPLED")
        for n in tree.nodes:
            if n.type != 'TEX_IMAGE' or not n.image or "basecolor" in n.image.name.lower():
                continue
            if "normal" in n.image.name.lower():
                if n.image.size[0] > TEX // 2:
                    n.image.scale(TEX // 2, TEX // 2)
                continue
            for out in n.outputs:
                for l in list(out.links):
                    cut.append((tree, l.from_socket, l.to_socket))
                    tree.links.remove(l)
        bsdf.inputs["Roughness"].default_value = 1.0
        bsdf.inputs["Metallic"].default_value = 0.0
    for other in bpy.data.objects:
        other.select_set(False)
    o.select_set(True)
    bpy.context.view_layer.objects.active = o
    bpy.ops.export_scene.gltf(filepath="%s/%s.glb" % (OUT, NAME), export_format='GLB', use_selection=True,
                              export_animations=False, export_yup=True, export_image_format='JPEG', export_jpeg_quality=88)
    for tree, a, b in cut:
        tree.links.new(a, b)


def build_all(write=True):
    for img in bpy.data.images:
        if "cave" in img.name and "normal" in img.name:
            img.reload()                  # halved for the last export: back to what it came as
    objs = [make(i) for i in range(len(PIECES))]
    rock = match_colours(objs)
    joins = []
    x = 0.0
    for o in objs[:-1]:
        x += float(o["width"]) - OVERLAP
        joins.append([round(x, 2), round(x + OVERLAP, 2)])
    names = [q.name for q in objs]
    o = fuse(objs)
    name_parts(o, names)
    report = check(o)
    backing(o)
    meta = {"scale": SCALE, "rock": rock, "dark": list(DARK), "lamp": LAMP, "joins": joins,
            "edge": {"ceiling": EDGE_CEIL, "bottom": EDGE_BOTTOM, "top": EDGE_TOP, "floor_face": LIP_FLOOR,
                     "ceiling_face": LIP_CEIL, "back": BACK_END},
            NAME: info(o)}
    d = meta[NAME]
    fl = np.array(d["floor"])
    ce = np.array(d["ceiling"])
    print("fused:", report)
    print("%s %.1f m long  floor %.2f..%.2f  mouth %.2f..%.2f (median %.2f)  profile read at %d of %d points" % (
        NAME, d["width"], fl.min(), fl.max(), (ce - fl).min(), (ce - fl).max(), float(np.median(ce - fl)), d["read"], d["of"]))
    if write:
        export(o)
        with open(os.path.join(OUT, "caves.json"), "w", encoding="utf-8") as f:
            json.dump(meta, f, indent=1)
    return o
