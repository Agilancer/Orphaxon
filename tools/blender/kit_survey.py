# Looks over a new Tripo sheet before it gets its entry in kit_pieces.py: takes it apart as kit.py will, works out for each
# piece the turn that lays its flat faces along the axes, and draws every piece from the front, the right and above, as it
# came and as it would stand after that turn.
#
#   kit_survey.survey("19 Walls and windows", "<folder for the picture>")
#   kit_survey.check("walls_windows", "<folder for the picture>")      the same for the entry once it is written
#
# The turn is only a proposal: a piece may still need a quarter turn more to face the camera, and a natural one needs none.

import bpy
import json
import math
import os
import numpy as np
from mathutils import Matrix, Vector

import kit


def turned(e):
    return (Matrix.Rotation(math.radians(e[2]), 4, "Z") @ Matrix.Rotation(math.radians(e[1]), 4, "Y")
            @ Matrix.Rotation(math.radians(e[0]), 4, "X"))


def square_up(me, rng):
    """The turn (degrees about x, y, z) that makes the most of a mesh face squarely along an axis, and how much does,
    before and after."""
    n = len(me.polygons)
    nn = np.empty(n * 3, np.float32)
    me.polygons.foreach_get("normal", nn)
    nn = nn.reshape(-1, 3)
    a = np.empty(n, np.float32)
    me.polygons.foreach_get("area", a)
    few = rng.choice(n, min(n, 9000), replace=False, p=a / a.sum())
    many = rng.choice(n, min(n, 60000), replace=False, p=a / a.sum())

    def facing(e, pick):
        d = nn[pick] @ np.array(turned(e).to_3x3(), np.float32).T
        d = d * d
        d = d * d * d
        return float((d * d).sum() / len(pick))

    def score(e, pick):                                    # ties go to the smaller turn
        return facing(e, pick) - 0.00004 * sum(abs(t) for t in e)

    tries = [(x, y, z) for z in range(-45, 46, 5) for x in range(-25, 26, 5) for y in range(-25, 26, 5)]
    best = max(((score(e, few), e) for e in tries), key=lambda b: b[0])[1]
    top, step = facing(best, many), 2.5
    while step > 0.1:
        moved = False
        for k in range(3):
            for sign in (-1, 1):
                e = list(best)
                e[k] += sign * step
                v = facing(e, many)
                if v > top:
                    best, top, moved = tuple(e), v, True
        if not moved:
            step *= 0.5
    return [round(float(t), 1) for t in best], round(facing((0, 0, 0), many), 3), round(top, 3)


def check(key, folder):
    """The pieces of a sheet as their entries in kit_pieces.py have them stand, from the front, the right and above, with
    a line where the ground (or the wall, or the ceiling) is: what to look at before kit.py's long work on it."""
    sc = kit.workshop()
    found = kit.gather(key)
    cell, made = 1.12, []
    for k, (o, p) in enumerate(zip(found, kit.SHEETS[key]["pieces"])):
        kit.stand(o, p)
        co = kit.coords(o.data)
        lo, hi = co.min(0), co.max(0)
        size = hi - lo
        print("STANDS %-22s w %.2f  d %.2f  h %.2f  origin at %s" % (p["name"], *size, [round(float(v), 2) for v in -lo / size]))
        for r, V in enumerate((Matrix.Identity(4), Matrix.Rotation(-math.pi / 2, 4, "Z"), Matrix.Rotation(math.pi / 2, 4, "X"))):
            q = o.copy()
            sc.collection.objects.link(q)
            made.append(q)
            q.matrix_world = (Matrix.Translation((k * cell, 0, -r * cell)) @ Matrix.Scale(1 / float(size.max()), 4) @ V
                              @ Matrix.Translation([-float(v) for v in (lo + hi) / 2]))
        o.hide_render = True
    picture(sc, len(found), 3, cell, os.path.join(folder, "check %s.png" % key))
    for o in made + found:
        bpy.data.objects.remove(o)
    kit.sweep()
    kit.remember()
    print("checked", key)


def picture(sc, n, rows, cell, path):
    cd = bpy.data.cameras.new("kitcam")
    cam = bpy.data.objects.new("kitcam", cd)
    sc.collection.objects.link(cam)
    cam.rotation_euler = (math.pi / 2, 0, 0)
    cam.location = ((n - 1) * cell / 2, -20, -(rows - 1) / 2 * cell)
    sc.camera = cam
    r = sc.render
    r.engine = "BLENDER_WORKBENCH"
    sh = sc.display.shading
    sh.light, sh.color_type, sh.show_cavity, sh.cavity_type = "STUDIO", "TEXTURE", True, "BOTH"
    r.resolution_x, r.resolution_y = int(300 * n), 300 * rows
    cd.type, cd.ortho_scale, cd.clip_end = "ORTHO", cell * max(n, rows), 100
    r.filepath = path
    bpy.ops.render.render(write_still=True)
    bpy.data.objects.remove(cam)


def survey(name, folder, flip=True):
    sc = kit.workshop()
    found = kit.split(os.path.join(kit.SRC, name + " (meshopt).glb"), flip)
    rng = np.random.default_rng(1)
    cell, made, notes = 1.12, [], []
    for k, o in enumerate(found):
        o.data.transform(o.matrix_world)
        o.matrix_world = Matrix.Identity(4)
        turn, before, after = square_up(o.data, rng)
        co = kit.coords(o.data)
        size = co.max(0) - co.min(0)
        notes.append(dict(piece=k + 1, turn=turn, square=[before, after], size=[round(float(v), 3) for v in size]))
        print("PIECE %d  %d faces  size %s  turn %s  square %.3f -> %.3f"
              % (k + 1, len(o.data.polygons), notes[-1]["size"], turn, before, after))
        some = co[rng.choice(len(co), min(len(co), 40000), replace=False)]
        for c, E in enumerate((Matrix.Identity(4), turned(turn))):
            for r, V in enumerate((Matrix.Identity(4), Matrix.Rotation(-math.pi / 2, 4, "Z"), Matrix.Rotation(math.pi / 2, 4, "X"))):
                R = V @ E
                p = some @ np.array(R.to_3x3(), np.float32).T
                lo, hi = p.min(0), p.max(0)
                q = o.copy()
                sc.collection.objects.link(q)
                made.append(q)
                q.matrix_world = (Matrix.Translation((k * cell, 0, -(r + 3 * c) * cell)) @ Matrix.Scale(1 / float((hi - lo).max()), 4)
                                  @ Matrix.Translation(Vector([-float(v) for v in (lo + hi) / 2])) @ R)
        o.hide_render = True
    picture(sc, len(found), 6, cell, os.path.join(folder, "survey %s.png" % name))
    with open(os.path.join(folder, "survey %s.json" % name), "w", encoding="utf-8") as f:
        json.dump(notes, f, indent=1)
    for o in made + found:
        bpy.data.objects.remove(o)
    kit.sweep()
    kit.remember()
    print("surveyed", name)
