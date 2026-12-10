# Makes the burrower out of the worm Tripo made, which lay bent double and had a mouth at both ends. Called by
# kit_enemies.py.
#
#   1. The line through the middle of its body is found, and the body is bent straight along it.
#   2. The smaller head is cut off, skin that the bend pulled long is covered, and the body thins out into a tail that lies
#      on the ground.
#   3. It gets a chain of bones from tail to head, and its moves, each made from the curve its body should follow:
#        idle     the front of it reared up, swaying
#        slither  the body going in waves
#        burst    up out of the ground at its origin, a strike forward and down, and back under
#      In the first two it lies on the ground with its middle at the origin; "burst" begins and ends out of sight.

import bmesh
import bpy
import math
import numpy as np
from mathutils import Matrix, Vector

BONES = 16
FPS = 30
# the middle of the body as it came, from the tip of the head it keeps to the tip of the other (shares of its length,
# seen from above; found again exactly by middle())
ROUGH = [(-0.154, -0.440), (-0.175, -0.370), (-0.246, -0.185), (-0.300, 0.0), (-0.250, 0.165), (-0.130, 0.275),
         (-0.020, 0.315), (0.100, 0.300), (0.215, 0.215), (0.300, 0.140), (0.340, 0.020), (0.320, -0.165),
         (0.315, -0.350), (0.310, -0.390)]


def ease(x):
    x = np.clip(x, 0, 1)
    return x * x * (3 - 2 * x)


def along(path, n):
    """The same path with n points evenly along it."""
    d = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(path, axis=0), axis=1))])
    t = np.linspace(0, d[-1], n)
    return np.stack([np.interp(t, d, path[:, k]) for k in range(path.shape[1])], 1)


def nearest(path, p):
    """For each point, how far along the path the nearest place is (beyond its ends, straight on), and that place."""
    a, b = path[:-1], path[1:]
    d = b - a
    l = np.linalg.norm(d, axis=1)
    start = np.concatenate([[0], np.cumsum(l)])
    best = np.full(len(p), 1e9)
    s = np.zeros(len(p))
    for i in range(len(a)):
        t = ((p - a[i]) @ d[i]) / l[i] ** 2
        t = np.clip(t, -50 if i == 0 else 0, 50 if i == len(a) - 1 else 1)
        q = a[i] + t[:, None] * d[i]
        far = np.linalg.norm(p - q, axis=1)
        take = far < best
        best[take] = far[take]
        s[take] = start[i] + t[take] * l[i]
    return s, best


def middle(co):
    """The line through the middle of the body."""
    lo, hi = co.min(0), co.max(0)
    mid, size = (lo + hi) / 2, float((hi - lo).max())
    path = np.array([(x * size + mid[0], y * size + mid[1], mid[2]) for x, y in ROUGH])
    path = along(path, 40)
    for _ in range(12):
        s, _far = nearest(path, co)
        total = np.linalg.norm(np.diff(path, axis=0), axis=1).sum()
        new = path.copy()
        for i, at in enumerate(np.linspace(0, total, len(path))):
            near = np.abs(s - at) < total / len(path) * 1.2
            if near.sum() > 30 and 1 < i < len(path) - 2:
                q = co[near]
                new[i] = (np.percentile(q, 4, 0) + np.percentile(q, 96, 0)) / 2     # (the middle of its outline)
        for _k in range(4):
            new[1:-1] = new[1:-1] * 0.5 + (new[:-2] + new[2:]) * 0.25
        path = along(new, len(path))
    return path


# Where the skin on the inside of the bend is pulled into smooth fans (shares of the length, and the angle around the body
# in degrees, -90 the belly), how much thicker the cover is than where it is taken from, and whether it is mirrored.
FANS = [((0.335, 0.545), (-172, 14), 1.10, False), ((0.685, 0.845), (-165, -15), 1.06, True)]
SOUND = (0.53, 0.698)                                     # the belly between them is as it came


def cover(bm, was, end):
    """The fans are cut loose and sunk into the body, and a copy of the sound belly is laid over each, its rim tucked in."""
    def around(p):
        return math.degrees(math.atan2(p.z, p.x)), math.hypot(p.x, p.z)

    def pulled(f):
        ys = [v.co.y for v in f.verts]
        now = max((e.verts[0].co - e.verts[1].co).length for e in f.edges)
        then = max((e.verts[0][was] - e.verts[1][was]).length for e in f.edges)
        return max(ys) - min(ys) > 0.03 * end and now > 3 * then

    fans = [f for f in bm.faces if pulled(f)]
    sound = []
    for f in bm.faces:
        c = f.calc_center_median()
        if SOUND[0] < c.y / end < SOUND[1]:
            sound.append((f, around(c)[0]))
    covers = []
    for (y0, y1), (a0, a1), thick, mirror in FANS:
        take = [f for f, a in sound if a0 < (-180 - a if mirror and a < 0 else a) < a1]
        new = bmesh.ops.duplicate(bm, geom=list({v for f in take for v in f.verts}) + list({e for f in take for e in f.edges}) + take)
        for v in (g for g in new["geom"] if isinstance(g, bmesh.types.BMVert)):
            t = (v.co.y / end - SOUND[0]) / (SOUND[1] - SOUND[0])
            if mirror:
                t, v.co.x = 1 - t, -v.co.x                # turned end for end and left for right: its faces stay outside
            a = around(v.co)[0]
            rim = min(t / 0.12, (1 - t) / 0.12, (a - a0) / 18, (a1 - a) / 18)
            much = 0.84 + (thick - 0.84) * float(ease(rim))
            v.co = Vector((v.co.x * much, (y0 + t * (y1 - y0)) * end, v.co.z * much))
        covers.append(len(take))
    loose = bmesh.ops.split(bm, geom=fans)["geom"]
    for v in (g for g in loose if isinstance(g, bmesh.types.BMVert)):
        v.co.x *= 0.8
        v.co.z *= 0.8
    print("KIT burrower: %d faces pulled long, covered with %s" % (len(fans), covers))


def unbend(mesh):
    """The body straight, its mouth toward -Y and its belly on the ground at z = 0; the bent shape's size is kept."""
    co = np.empty(len(mesh.data.vertices) * 3, np.float32)
    mesh.data.vertices.foreach_get("co", co)
    co = co.reshape(-1, 3).astype(np.float64)
    m = np.array(mesh.matrix_world)
    co = co @ m[:3, :3].T + m[:3, 3]
    path = along(middle(co), 160)
    s, _ = nearest(path, co)
    total = float(np.linalg.norm(np.diff(path, axis=0), axis=1).sum())
    at = np.linspace(0, total, len(path))
    t = np.gradient(path, axis=0)
    t /= np.linalg.norm(t, axis=1)[:, None]
    for _ in range(6):
        t[1:-1] = t[1:-1] * 0.5 + (t[:-2] + t[2:]) * 0.25
    t /= np.linalg.norm(t, axis=1)[:, None]

    def there(table, s):
        return np.stack([np.interp(s, at, table[:, k]) for k in range(3)], 1)
    c, tv = there(path, s), there(t, s)
    tv /= np.linalg.norm(tv, axis=1)[:, None]
    c = c + tv * (s - np.clip(s, 0, total))[:, None]
    up = np.array([0, 0, 1.0]) - tv * tv[:, 2:3]
    up /= np.linalg.norm(up, axis=1)[:, None]
    side = np.cross(tv, up)
    off = co - c
    x, z = (off * side).sum(1), (off * up).sum(1)
    # Straightening pulls the skin on the inside of the bend long. Two things against that: the body is made as long as a
    # line nearer the inside, and it is rolled, from the neck on, until that side is its belly and lies on the ground.
    thick = float(np.median(np.hypot(x, z)))
    bend = np.linalg.norm(np.gradient(t, at, axis=0), axis=1)
    for _ in range(8):
        bend[1:-1] = bend[1:-1] * 0.5 + (bend[:-2] + bend[2:]) * 0.25
    less = 1 - np.clip(0.55 * thick * bend, 0, 0.6)
    length = np.concatenate([[0], np.cumsum((less[1:] + less[:-1]) / 2 * np.diff(at))])
    heart = path.mean(0)
    k = len(path) // 2
    inside = np.sign(np.dot(heart - path[k], np.cross(t[k], (0, 0, 1))))      # on its right (+1) or its left
    roll = inside * math.pi / 2 * ease((s / total - 0.13) / 0.16)
    x, z = x * np.cos(roll) + z * np.sin(roll), z * np.cos(roll) - x * np.sin(roll)
    s = np.interp(s, at, length) + np.minimum(s, 0) + np.maximum(s - total, 0)
    cut = total - 0.30 * float((co.max(0) - co.min(0)).max())
    new = np.stack([x, s, z], 1)

    # the other head goes: the body ends where its neck is
    end = float(np.interp(cut, at, length))
    bm = bmesh.new()
    bm.from_mesh(mesh.data)
    bm.verts.ensure_lookup_table()
    was = bm.verts.layers.float_vector.new("was")         # (how it lay, to find where it is pulled long)
    for v, p in zip(bm.verts, new):
        v[was] = v.co
        v.co = Vector(p)
    bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=(0, end, 0), plane_no=(0, 1, 0),
                           clear_outer=True)
    bodies, seen = [], set()                              # bits of the other head's teeth may be left behind
    for v in bm.verts:
        if v in seen:
            continue
        seen.add(v)
        body, todo = [], [v]
        while todo:
            w = todo.pop()
            body.append(w)
            for e in w.link_edges:
                o = e.other_vert(w)
                if o not in seen:
                    seen.add(o)
                    todo.append(o)
        bodies.append(body)
    bodies.sort(key=len)
    for body in bodies[:-1]:
        if len(body) < 40 and np.mean([v.co.y for v in body]) > end * 0.8:
            bmesh.ops.delete(bm, geom=body, context="VERTS")
    cover(bm, was, end)
    bm.verts.layers.float_vector.remove(was)
    # its belly on the ground, and the tail
    zs = np.array([v.co.z for v in bm.verts])
    ys = np.array([v.co.y for v in bm.verts])
    edge = np.array([np.percentile(zs[np.abs(ys - y) < end * 0.04], 6) for y in np.linspace(0, end, 24)])
    k = np.ones(5) / 5
    edge = np.convolve(np.pad(edge, 2, mode="edge"), k, "valid")
    for v in bm.verts:
        floor = np.interp(v.co.y, np.linspace(0, end, 24), edge)
        thin = 1 - 0.95 * float(ease((v.co.y / end - 0.42) / 0.58)) ** 1.15
        v.co.x *= thin
        v.co.z = (v.co.z - floor) * thin
    rim = [e for e in bm.edges if e.is_boundary and all(v.co.y > end * 0.98 for v in e.verts)]
    if rim:
        bmesh.ops.holes_fill(bm, edges=rim, sides=0)
        bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 3])
    bmesh.ops.translate(bm, verts=bm.verts[:], vec=(0, -end / 2, 0))
    bm.normal_update()
    bm.to_mesh(mesh.data)
    bm.free()
    mesh.matrix_world.identity()
    if mesh.data.has_custom_normals:
        with bpy.context.temp_override(object=mesh, active_object=mesh, selected_objects=[mesh]):
            bpy.ops.mesh.customdata_custom_splitnormals_clear()
    mesh.data.shade_smooth()
    return end


def bones(mesh):
    """A chain from the tail's tip to the mouth, and which part of the skin follows which bone."""
    co = np.empty(len(mesh.data.vertices) * 3, np.float32)
    mesh.data.vertices.foreach_get("co", co)
    co = co.reshape(-1, 3)
    lo, hi = float(co[:, 1].min()), float(co[:, 1].max())
    n = BONES
    y = np.linspace(hi, lo, n + 1)                        # the tail lies at +Y
    z = np.array([max(0.02 * (hi - lo), float(np.median(co[np.abs(co[:, 1] - v) < (hi - lo) / n, 2]))) for v in y])
    z = np.convolve(np.pad(z, 1, mode="edge"), np.ones(3) / 3, "valid")
    ad = bpy.data.armatures.new("burrower")
    arm = bpy.data.objects.new("burrower", ad)
    bpy.context.scene.collection.objects.link(arm)
    for o in bpy.context.scene.objects:
        o.select_set(False)
    bpy.context.view_layer.objects.active = arm
    arm.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    root = ad.edit_bones.new("root")
    root.head, root.tail = (0, 0, 0), (0, 0, 0.1 * (hi - lo))
    root.use_deform = False
    last = root
    for i in range(n):
        b = ad.edit_bones.new("spine_%02d" % (i + 1))
        b.head, b.tail = (0, float(y[i]), float(z[i])), (0, float(y[i + 1]), float(z[i + 1]))
        b.align_roll(Vector((0, 0, 1)))
        b.parent = last
        last = b
    bpy.ops.object.mode_set(mode="OBJECT")
    mesh.parent = arm
    mesh.matrix_parent_inverse.identity()
    mesh.matrix_basis.identity()
    groups = [mesh.vertex_groups.new(name="spine_%02d" % (i + 1)) for i in range(n)]
    f = np.clip((hi - co[:, 1]) / (hi - lo) * n - 0.5, 0, n - 1)      # the head moves as one: its last bones alike
    a = np.floor(f).astype(int)
    w = f - a
    for i in range(n):
        for share, who in ((1 - w, a == i), (w, a == i - 1)):
            for v in np.flatnonzero(who & (share > 0.001)):
                groups[i].add([int(v)], float(share[v]), "ADD")
    mod = mesh.modifiers.new("skeleton", "ARMATURE")
    mod.object = arm
    return arm


def pose(arm, frame, joints):
    """The chain laid along a curve: joints are the places of its n + 1 ends, tail first, in metres of the armature."""
    parent = Matrix.Identity(3)
    rest_parent = Matrix.Identity(3)
    for i in range(BONES):
        pb = arm.pose.bones["spine_%02d" % (i + 1)]
        rest = pb.bone.matrix_local.to_3x3()
        way = (Vector(joints[i + 1]) - Vector(joints[i])).normalized()
        # turned from the bone before it by no more than it must, so that the skin does not twist
        carried = parent @ rest_parent.inverted() @ rest
        turn = (carried @ Vector((0, 1, 0))).rotation_difference(way).to_matrix()
        now = turn @ carried
        local = rest.inverted() @ rest_parent @ parent.inverted() @ now
        pb.rotation_mode = "QUATERNION"
        q = local.to_quaternion()
        if i in pose.last and pose.last[i].dot(q) < 0:
            q.negate()
        pose.last[i] = q.copy()
        pb.rotation_quaternion = q
        pb.keyframe_insert("rotation_quaternion", frame=frame)
        if i == 0:
            pb.location = rest.inverted() @ (Vector(joints[0]) - pb.bone.head_local)
            pb.keyframe_insert("location", frame=frame)
        parent, rest_parent = now, rest


pose.last = {}


def moves(arm):
    """Its moves as actions, named as kit_enemies.py looks for them."""
    heads = [arm.data.bones["spine_%02d" % (i + 1)] for i in range(BONES)]
    rest = np.array([list(b.head_local) for b in heads] + [list(heads[-1].tail_local)])
    step = float(np.linalg.norm(np.diff(rest, axis=0), axis=1).mean())
    long = step * BONES
    part = np.linspace(0, 1, BONES + 1)                   # 0 the tail's tip, 1 the mouth
    made = []

    def chain(first, angles, sway=None):
        """Joints from the tail's tip on: each stretch at an angle up from level (radians), and to the side."""
        p = [np.array(first, float)]
        for i, a in enumerate(angles):
            b = sway[i] if sway is not None else 0.0
            p.append(p[-1] + step * np.array([math.sin(b) * math.cos(a), -math.cos(b) * math.cos(a), math.sin(a)]))
        return np.array(p)

    def action(name, frames, joints):
        act = bpy.data.actions.new(name)
        ad = arm.animation_data_create()
        ad.action = act
        pose.last = {}
        for f in range(frames + 1):
            pose(arm, f + 1, joints(f / frames))
        made.append(act)

    seg = (part[:-1] + part[1:]) / 2
    slope = np.arcsin(np.clip(np.diff(rest[:, 2]) / step, -0.9, 0.9))         # the rest shape's own rise to the head

    def idle(t):
        w = 2 * math.pi * t
        # from the ground up in the last half of it, and level again at the head
        rise = 1.15 * ease((seg - 0.42) / 0.22) - 1.35 * ease((seg - 0.74) / 0.22)
        a = slope * (1 - ease((seg - 0.4) / 0.2)) + rise * (1 + 0.10 * math.sin(w)) + 0.18 * ease((seg - 0.5) / 0.5) * np.sin(w - 4 * seg)
        s = 0.22 * ease((seg - 0.4) / 0.6) * np.sin(w - 3 * seg) + 0.25 * np.sin(7 * seg) * (1 - ease((seg - 0.5) / 0.3))
        return chain(rest[0], a, s)

    def slither(t):
        w = 2 * math.pi * t
        # humps that run from tail to head; what would be under the ground is lifted onto it
        size = 0.10 * long * np.sin(math.pi * np.clip(part * 0.9 + 0.08, 0, 1)) ** 0.8
        lift = size * 0.5 * (1 - np.cos(2 * math.pi * 1.6 * part - w)) * ease(part / 0.15)
        side = 0.045 * long * np.sin(2 * math.pi * 1.6 * part - w + 1.2) * (0.4 + 0.6 * (1 - part))
        want = np.stack([side, rest[:, 1], rest[:, 2] + lift], 1)
        path = want[::-1]                                 # laid from the head back, every bone its own length
        d = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(path, axis=0), axis=1))])
        out = np.stack([np.interp(np.arange(BONES + 1) * step, d, path[:, k]) for k in range(3)], 1)
        over = np.arange(BONES + 1) * step - d[-1]
        out[over > 0, 1] += over[over > 0]
        return out[::-1]

    def burst(t):
        # how much of it is out of the ground, and how far over it bends
        key = [0.00, 0.10, 0.26, 0.42, 0.50, 0.60, 0.72, 1.00]
        out = np.interp(t, key, [-0.15, -0.02, 0.70, 0.74, 0.78, 0.78, 0.70, -0.15]) * long
        bend = np.interp(t, key, [0.0, 0.0, 0.35, -0.25, 2.2, 2.35, 1.6, 0.0])
        fine = np.linspace(0, 1.6 * long, 240)            # the curve from the hole on
        turn = bend * ease((fine / max(out, 0.2 * long) - 0.15) / 0.85)
        ds = fine[1] - fine[0]
        y = -np.concatenate([[0], np.cumsum(np.sin(turn[:-1]) * ds)])
        z = np.concatenate([[0], np.cumsum(np.cos(turn[:-1]) * ds)])
        d = out - (1 - part) * long                       # how far along it each joint is (below 0: in the ground)
        yy = np.where(d > 0, np.interp(d, fine, y), 0.0)
        zz = np.where(d > 0, np.interp(d, fine, z), d)
        x = 0.02 * long * np.sin(14 * t + 5 * part) * ease(d / long + 0.2)
        return np.stack([x, yy, zz], 1)

    action("idle", 72, idle)
    action("slither", 36, slither)
    action("burst", 84, burst)
    arm.animation_data.action = None
    for pb in arm.pose.bones:
        pb.matrix_basis.identity()
    return made


def make(mesh):
    """The bent worm's mesh, made into the burrower: the skeleton (its moves are actions of the file)."""
    unbend(mesh)
    arm = bones(mesh)
    moves(arm)
    return arm
