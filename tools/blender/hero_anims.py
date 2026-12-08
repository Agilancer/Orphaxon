# The hero's animations, posed by code in Blender (run through Blender MCP):
#   G = {}; exec(open(r"F:/ORPHAXON/tools/blender/hero_anims.py", encoding="utf-8").read(), G); G["build_all"]()
#
# He is built facing -Y, up +Z, his right hand side (the cannon) toward -X, about 0.82 m tall. Directions below are
# written as (right, forward, up) and turned into world vectors by V().
#
# The game plays two clips at once:
#   a BASE clip for the hips, the lowest spine bone and the legs: stand, run, jump, fall, land, duck
#   an AIM clip for the chest, head and arms: aim_fwd, aim_dup (45 up), aim_up, aim_ddown (45 down), aim_down
# Every base clip leaves the lowest spine bone at the same tilt, so an aim pose points the cannon the same way
# whatever the legs are doing. Each aim clip starts kicked back (frame 0) and settles: restarting it is the recoil
# of a shot. "spin" is the somersault of a moving jump and takes the whole body.
import math

import bpy
from mathutils import Matrix, Vector

P = "mixamorig:"
FPS = 30
LEGS = [s + n for s in ("Left", "Right") for n in ("UpLeg", "Leg", "Foot", "ToeBase")]
LOWER = ["Hips", "Spine"] + LEGS
FINGERS = ["LeftHand" + f + str(i) for f in ("Thumb", "Index", "Middle", "Ring", "Pinky") for i in (1, 2, 3)]
UPPER = ["Spine1", "Spine2", "Neck", "Head", "LeftShoulder", "LeftArm", "LeftForeArm", "LeftHand",
         "RightShoulder", "RightArm", "RightForeArm"] + FINGERS
CHEST_TILT = 4.0          # degrees forward the lowest spine bone leans in every base clip
_last = {}
_cur = [None]             # the clip being keyed (kept off the armature while a pose is being made: see reset)


def arm():
    return bpy.data.objects["Armature"]


def pb(n):
    return arm().pose.bones[P + n]


def V(r=0.0, f=0.0, u=0.0):
    """(right, forward, up) -> world"""
    return Vector((-r, -f, u))


def upd():
    bpy.context.view_layer.update()


def reset():
    # with a clip attached, Blender would put its keyed values back in the middle of posing
    if arm().animation_data:
        arm().animation_data.action = None
    for b in arm().pose.bones:
        b.rotation_mode = 'QUATERNION'
        b.location = (0, 0, 0)
        b.rotation_quaternion = (1, 0, 0, 0)
        b.scale = (1, 1, 1)
    upd()


def head(n):
    return arm().matrix_world @ pb(n).head


def rest_head(n):
    return arm().matrix_world @ arm().data.bones[P + n].head_local


def point(n, d, twist=0.0):
    """Lays bone n along world direction d, rolled as near to its rest roll as that direction allows, then twisted."""
    b = pb(n)
    mw = arm().matrix_world
    rest = mw.to_3x3() @ b.bone.matrix_local.to_3x3()
    y = Vector(d).normalized()
    z0 = rest.col[2]
    z = z0 - y * z0.dot(y)
    if z.length < 1e-4:
        z = rest.col[0].cross(y)
    z.normalize()
    x = y.cross(z)
    rot = Matrix((x, y, z)).transposed()
    if twist:
        rot = Matrix.Rotation(math.radians(twist), 3, y) @ rot
    h = (mw @ b.matrix).translation.copy()
    b.matrix = mw.inverted() @ (Matrix.Translation(h) @ rot.to_4x4())
    upd()


def turn(n, axis, deg):
    """Turns bone n (and all it carries) about a world axis through its head."""
    b = pb(n)
    mw = arm().matrix_world
    m = mw @ b.matrix
    h = m.translation.copy()
    m2 = Matrix.Translation(h) @ Matrix.Rotation(math.radians(deg), 4, Vector(axis)) @ Matrix.Translation(-h) @ m
    b.matrix = mw.inverted() @ m2
    upd()


def pitch(n, deg):
    """forward (positive) or back"""
    turn(n, (1, 0, 0), deg)


def hips(off=(0, 0, 0), lean=0.0, yaw=0.0, roll=0.0):
    """Places the hips: an offset (right, forward, up) from where they rest, leaning forward, turned, rolled."""
    b = pb("Hips")
    mw = arm().matrix_world
    rest = mw @ b.bone.matrix_local
    h = rest.translation + V(*off)
    rot = Matrix.Rotation(math.radians(yaw), 4, (0, 0, 1)) @ Matrix.Rotation(math.radians(lean), 4, (1, 0, 0)) \
        @ Matrix.Rotation(math.radians(roll), 4, (0, 1, 0))
    b.matrix = mw.inverted() @ (Matrix.Translation(h) @ rot @ Matrix.Translation(-rest.translation) @ rest)
    upd()


def chest_base():
    """The lowest spine bone at its standard tilt, whatever the hips are doing (see the top of the file)."""
    a = math.radians(CHEST_TILT)
    point("Spine", V(0, math.sin(a), math.cos(a)))


def two_bone(a, b, target, pole):
    """Bones a then b reach from a's head to the target, the joint between them pushed toward the pole."""
    h = head(a)
    l1 = pb(a).length
    l2 = pb(b).length
    d = Vector(target) - h
    dist = min(d.length, (l1 + l2) * 0.999)
    dn = d.normalized()
    along = (l1 * l1 + dist * dist - l2 * l2) / (2.0 * dist)
    out = math.sqrt(max(l1 * l1 - along * along, 0.0))
    pv = Vector(pole) - dn * Vector(pole).dot(dn)
    if pv.length < 1e-5:
        pv = Vector((0, -1, 0))
    pv.normalize()
    k = h + dn * along + pv * out
    point(a, k - h)
    point(b, (h + dn * dist) - k)


def leg(side, ankle, toes=0.0, knee=None, out=0.0):
    """A leg by where its ankle goes: (right, forward, up) from that leg's own resting ankle. toes: degrees the toes
    point down (negative: up). The knee goes forward unless told otherwise."""
    rest = rest_head(side + "Foot")
    two_bone(side + "UpLeg", side + "Leg", rest + V(*ankle), knee if knee is not None else V(0, 1, 0.15))
    fb = arm().data.bones[P + side + "Foot"]
    d = (arm().matrix_world.to_3x3() @ (fb.tail_local - fb.head_local)).normalized()
    d = Matrix.Rotation(math.radians(toes), 3, (1, 0, 0)) @ d
    if out:
        d = Matrix.Rotation(math.radians(out * (1 if side == "Left" else -1)), 3, (0, 0, 1)) @ d
    point(side + "Foot", d)
    tb = arm().data.bones[P + side + "ToeBase"]
    td = (arm().matrix_world.to_3x3() @ (tb.tail_local - tb.head_local)).normalized()
    # the toes stay flat to the ground while the heel lifts
    point(side + "ToeBase", Matrix.Rotation(math.radians(min(0.0, toes) * 0.0 + max(0.0, toes) * 0.25), 3, (1, 0, 0)) @ td)


def curl_left_hand(deg):
    """The left hand's fingers curled: his off hand is a loose fist, not a flat palm."""
    mw3 = arm().matrix_world.to_3x3()
    for n in FINGERS:
        b = pb(n)
        rest = mw3 @ b.bone.matrix_local.to_3x3()
        axis = (0, 1, 0) if "Thumb" not in n else (0.3, 0.6, -0.74)
        k = deg * (0.6 if "Thumb" in n else 1.0)
        rw = Matrix.Rotation(math.radians(k), 3, Vector(axis).normalized())
        b.rotation_quaternion = (rest.inverted() @ rw @ rest).to_quaternion()
    upd()


# ---- keys --------------------------------------------------------------------------------------------------------------

def new_action(name):
    old = bpy.data.actions.get(name)
    if old:
        bpy.data.actions.remove(old)
    a = bpy.data.actions.new(name)
    a.use_fake_user = True
    if not arm().animation_data:
        arm().animation_data_create()
    _cur[0] = a
    _last.clear()
    return a


def key(frame, bones):
    ad = arm().animation_data
    ad.action = _cur[0]
    if _cur[0].slots:
        ad.action_slot = _cur[0].slots[0]
    for n in bones:
        b = pb(n)
        q = b.rotation_quaternion.copy()
        if n in _last and _last[n].dot(q) < 0.0:
            q.negate()
            b.rotation_quaternion = q
        _last[n] = q.copy()
        b.keyframe_insert("rotation_quaternion", frame=frame)
        if n == "Hips":
            b.keyframe_insert("location", frame=frame)


def finish(a, last, loop):
    a.frame_range = (0, last)
    a.use_frame_range = True
    a.use_cyclic = loop
    a["loop"] = loop


# ---- the legs' clips ---------------------------------------------------------------------------------------------------

def pose_stand(breath=0.0, sink=0.0):
    reset()
    hips((0, 0.0, -0.022 - sink + breath * 0.003), lean=3.0 + sink * 60.0)
    chest_base()
    leg("Left", (0.0, 0.055, 0.0), out=4)
    leg("Right", (0.0, -0.06, 0.0), out=8)


def stand():
    a = new_action("stand")
    for f, br in ((0, 0.0), (20, 1.0), (40, 0.0)):
        pose_stand(br)
        key(f, LOWER)
    finish(a, 40, True)


def pose_run(t):
    """One instant of the run, t in 0..1 round the cycle. Long, high-kneed strides; the hips lean and swing, and the
    chest is held steady over them."""
    reset()
    stride = 0.175
    bob = -0.04 - 0.02 * math.cos(4.0 * math.pi * t)
    hips((0, 0.02, bob), lean=13.0, yaw=7.0 * math.sin(2.0 * math.pi * t), roll=3.0 * math.sin(2.0 * math.pi * t))
    chest_base()
    for side, ph in (("Right", t), ("Left", (t + 0.5) % 1.0)):
        if ph < 0.4:
            s = ph / 0.4                       # on the ground, carried back under him
            x = stride * (1.0 - 2.0 * s)
            z = 0.0
            toes = -14.0 * (1.0 - s) ** 2 + 34.0 * s ** 3
        else:
            s = (ph - 0.4) / 0.6               # through the air: the heel kicks up behind, the knee drives forward
            e = s * s * (3.0 - 2.0 * s)
            x = stride * (-1.0 + 2.0 * e) + 0.03 * math.sin(math.pi * s)
            z = 0.2 * math.sin(math.pi * s) ** 0.85 * (1.0 - 0.25 * s) + 0.03 * math.sin(math.pi * min(1.0, s * 1.6))
            toes = 34.0 + 22.0 * math.sin(math.pi * min(1.0, s * 1.5)) - 70.0 * s ** 2
        leg(side, (0.0 if side == "Right" else 0.0, x, z + (0.012 if ph < 0.4 else 0.0) * 0.0), toes=toes,
            knee=V(0.1 if side == "Right" else -0.1, 1, 0.3))


def run():
    a = new_action("run")
    n = 18
    for f in range(n + 1):
        pose_run((f % n) / n)
        key(f, LOWER)
    finish(a, n, True)


def pose_jump():
    reset()
    hips((0, 0, 0.0), lean=-2.0)
    chest_base()
    leg("Right", (0.02, 0.13, 0.19), toes=28, knee=V(0.1, 1, 0.5))
    leg("Left", (0.0, -0.07, 0.07), toes=40, knee=V(-0.05, 1, 0.2))


def pose_fall():
    reset()
    hips((0, 0, 0.0), lean=2.0)
    chest_base()
    leg("Right", (0.01, 0.07, 0.035), toes=32, knee=V(0.1, 1, 0.3))
    leg("Left", (0.0, -0.05, 0.02), toes=38)


def jump():
    a = new_action("jump")
    pose_stand(0.0, 0.05)
    key(0, LOWER)
    pose_jump()
    key(3, LOWER)
    key(8, LOWER)
    finish(a, 8, False)


def fall():
    a = new_action("fall")
    pose_jump()
    key(0, LOWER)
    pose_fall()
    key(6, LOWER)
    key(10, LOWER)
    finish(a, 10, False)


def land():
    a = new_action("land")
    pose_stand(0.0, 0.11)
    key(0, LOWER)
    pose_stand(0.0, 0.13)
    key(2, LOWER)
    pose_stand(0.0, 0.0)
    key(9, LOWER)
    finish(a, 9, False)


def pose_duck(breath=0.0):
    """The kneel: the near (cannon side) knee down, the far foot planted ahead."""
    reset()
    hips((0, -0.03, -0.275 + breath * 0.003), lean=6.0)
    chest_base()
    leg("Left", (0.0, 0.15, 0.0), out=4, knee=V(-0.1, 1, 0.6))
    leg("Right", (0.0, -0.2, 0.05), toes=62, knee=V(0.05, 1, -0.9))


def duck():
    a = new_action("duck")
    for f, br in ((0, 0.0), (20, 1.0), (40, 0.0)):
        pose_duck(br)
        key(f, LOWER)
    finish(a, 40, True)


# ---- the chest, head and arms ------------------------------------------------------------------------------------------

def left_reach(target, pole, hand_dir=None):
    two_bone("LeftArm", "LeftForeArm", target, pole)
    fd = (head("LeftHand") - head("LeftForeArm")).normalized()
    point("LeftHand", Vector(hand_dir).normalized() if hand_dir is not None else fd)


def pose_aim(kind, kick=0.0):
    """The upper body for one aim. kick 1: thrown back by a shot. Built over the standing legs."""
    pose_stand()
    curl_left_hand(38)
    k = kick
    if kind == "fwd":
        pitch("Spine1", 2 - 2 * k)
        pitch("Spine2", 3 - 2 * k)
        point("RightShoulder", V(1, 0.06, -0.12))
        point("RightArm", V(0.32, -0.12 - 0.1 * k, -0.94))
        cd = V(-0.1, 1.0, 0.0 + 0.11 * k)
        point("RightForeArm", cd)
        point("LeftShoulder", V(-1, 0.25, -0.05))
        e = head("RightForeArm")
        left_reach(e + cd.normalized() * 0.145 + Vector((0, 0, 0.075)), V(-0.6, 0.2, -1), hand_dir=V(0.75, 0.55, -0.35))
        pitch("Neck", 3)
        pitch("Head", 2 - 3 * k)
    elif kind == "dup":
        pitch("Spine1", -6 - 2 * k)
        pitch("Spine2", -7 - 2 * k)
        point("RightShoulder", V(1, 0.1, 0.02))
        point("RightArm", V(0.3, 0.5 - 0.1 * k, -0.6))
        cd = V(-0.06, 0.707 - 0.08 * k, 0.707 + 0.08 * k)
        point("RightForeArm", cd)
        point("LeftShoulder", V(-1, 0.3, 0.05))
        e = head("RightForeArm")
        left_reach(e + cd.normalized() * 0.13 + V(0, 0.05, -0.06), V(-0.7, 0.1, -1), hand_dir=V(0.7, 0.5, 0.5))
        pitch("Neck", -8)
        pitch("Head", -12)
    elif kind == "up":
        pitch("Spine1", -4 - 1.5 * k)
        pitch("Spine2", -5 - 1.5 * k)
        point("RightShoulder", V(1, 0.05, 0.3))
        point("RightArm", V(0.3, 0.42, 0.72 - 0.12 * k))
        cd = V(-0.04, 0.06 - 0.1 * k, 1.0)
        point("RightForeArm", cd)
        point("LeftShoulder", V(-1, 0.05, -0.1))
        left_reach(head("LeftArm") + V(-0.07, 0.13, -0.2), V(-0.5, -0.9, -0.3), hand_dir=V(0.2, 1, 0.15))
        pitch("Neck", -14)
        pitch("Head", -18)
    elif kind == "ddown":
        pitch("Spine1", 7 - 2 * k)
        pitch("Spine2", 8 - 2 * k)
        point("RightShoulder", V(1, 0.08, -0.15))
        point("RightArm", V(0.34, 0.12 - 0.1 * k, -0.92))
        cd = V(-0.06, 0.707 + 0.07 * k, -0.707 + 0.07 * k)
        point("RightForeArm", cd)
        point("LeftShoulder", V(-1, 0.25, -0.1))
        e = head("RightForeArm")
        left_reach(e + cd.normalized() * 0.14 + V(0, 0.05, 0.06), V(-0.7, 0.1, -1), hand_dir=V(0.75, 0.5, -0.6))
        pitch("Neck", 9)
        pitch("Head", 12)
    elif kind == "down":
        pitch("Spine1", 6 - 2 * k)
        pitch("Spine2", 6 - 2 * k)
        point("RightShoulder", V(1, 0.05, -0.2))
        point("RightArm", V(0.5, 0.18, -0.85 + 0.1 * k))
        cd = V(-0.05, 0.1 - 0.08 * k, -1.0)
        point("RightForeArm", cd)
        point("LeftShoulder", V(-1, 0.0, 0.05))
        left_reach(head("LeftArm") + V(-0.2, 0.1, -0.08), V(-0.3, -1, -0.4), hand_dir=V(-0.6, 0.8, -0.1))
        pitch("Neck", 10)
        pitch("Head", 16)


def aim(kind):
    a = new_action("aim_" + kind)
    pose_aim(kind, 1.0)
    key(0, UPPER)
    pose_aim(kind, -0.15)
    key(4, UPPER)
    pose_aim(kind, 0.0)
    key(7, UPPER)
    key(10, UPPER)
    finish(a, 10, False)


# ---- the somersault ----------------------------------------------------------------------------------------------------

def spin():
    """A tight tuck turning forward about the middle of the ball he makes, once every 12 frames."""
    a = new_action("spin")
    reset()
    hips((0, 0, 0.0), lean=18.0)
    for n, d in (("Spine", 24), ("Spine1", 24), ("Spine2", 22), ("Neck", 16), ("Head", 18)):
        pitch(n, d)
    # knees to the chest, heels under him
    leg("Right", (0.03, 0.08, 0.39), toes=24, knee=V(0.2, 1, 1.25))
    leg("Left", (-0.03, 0.06, 0.37), toes=28, knee=V(-0.2, 1, 1.25))
    curl_left_hand(55)
    # the cannon folded across his shins, the off arm round his knee
    point("RightShoulder", V(1, 0.3, -0.15))
    point("RightArm", V(0.3, 0.6, -0.75))
    point("RightForeArm", V(-0.75, 0.6, 0.05))
    point("LeftShoulder", V(-1, 0.35, -0.15))
    left_reach(head("LeftArm") + V(0.12, 0.2, -0.17), V(-0.9, -0.2, -0.5))
    local = {b.name: b.rotation_quaternion.copy() for b in arm().pose.bones if b.name != P + "Hips"}
    centre = V(0, 0.09, 0.07)                # the ball's middle, from the hips
    n = 12
    bones = LOWER + UPPER
    for f in range(n + 1):
        ang = 360.0 * f / n
        reset()
        for name, q in local.items():
            arm().pose.bones[name].rotation_quaternion = q
        off = centre - Matrix.Rotation(math.radians(ang), 3, (1, 0, 0)) @ centre
        hips((-off.x, -off.y, off.z), lean=18.0 + ang)
        key(f, bones)
    finish(a, n, True)


# ---- everything --------------------------------------------------------------------------------------------------------

def build_all():
    bpy.context.scene.render.fps = FPS
    for old in list(bpy.data.actions):
        bpy.data.actions.remove(old)          # the stock clips go: these replace them
    stand()
    run()
    jump()
    fall()
    land()
    duck()
    for k in ("fwd", "dup", "up", "ddown", "down"):
        aim(k)
    spin()
    arm().animation_data.action = None
    reset()
    print("clips:", sorted(a.name for a in bpy.data.actions))


def show(base, aim_kind=None, frame=0, kick=0.0):
    """Poses him as the game would: a base clip's frame with an aim over it. For looking at."""
    fn = {"stand": pose_stand, "duck": pose_duck, "jump": pose_jump, "fall": pose_fall}
    if aim_kind:
        pose_aim(aim_kind, kick)
        up = {n: pb(n).rotation_quaternion.copy() for n in UPPER}
    if base == "run":
        pose_run(frame / 18.0)
    else:
        fn[base]()
    if aim_kind:
        for n, q in up.items():
            pb(n).rotation_quaternion = q
        upd()


def preview(base, aim_kind, frames, kick=0.0):
    """A throwaway clip of base frames with an aim over them, to look at as a strip."""
    a = new_action("_preview")
    for i, f in enumerate(frames):
        show(base, aim_kind, f, kick)
        key(i, LOWER + UPPER)
    bpy.context.scene.frame_start = 0
    bpy.context.scene.frame_end = max(1, len(list(frames)) - 1)
    return a


# ---- from the source model to the game's file --------------------------------------------------------------------------

SOURCE = r"F:/ORPHAXON/assets/hero/source/armored_warrior.glb"
OUT = r"F:/ORPHAXON/assets/hero/hero.glb"


def remove_right_hand():
    """He has no right hand: the cannon is his forearm. Its hand and finger bones go, and what they moved is given
    to the forearm, so the cannon is one rigid piece."""
    me = [o for o in bpy.data.objects if o.type == 'MESH' and len(o.vertex_groups) > 10][0]
    me.name = "Hero"
    names = [b.name for b in arm().data.bones if b.name.startswith(P + "RightHand")]
    if not names:
        return
    fa = me.vertex_groups[P + "RightForeArm"]
    gidx = {me.vertex_groups[n].index for n in names if n in me.vertex_groups}
    for v in me.data.vertices:
        add = sum(g.weight for g in v.groups if g.group in gidx)
        if add > 0.0:
            cur = sum(g.weight for g in v.groups if g.group == fa.index)
            fa.add([v.index], cur + add, 'REPLACE')
    for n in names:
        if n in me.vertex_groups:
            me.vertex_groups.remove(me.vertex_groups[n])
    bpy.context.view_layer.objects.active = arm()
    bpy.ops.object.mode_set(mode='EDIT')
    for n in names:
        arm().data.edit_bones.remove(arm().data.edit_bones[n])
    bpy.ops.object.mode_set(mode='OBJECT')


def from_source():
    """The whole road: the model as it was given, to the file the game loads."""
    bpy.ops.wm.read_homefile(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=SOURCE)
    remove_right_hand()
    build_all()
    export()


def export():
    for o in list(bpy.data.objects):
        if o.type == 'MESH' and o.name != "Hero":
            bpy.data.objects.remove(o)        # the importer's bone-shape sphere
    a = bpy.data.actions.get("_preview")
    if a:
        bpy.data.actions.remove(a)
    arm().animation_data.action = None
    reset()
    bpy.ops.object.select_all(action='DESELECT')
    for o in (arm(), bpy.data.objects["Hero"]):
        o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=OUT, export_format='GLB', use_selection=True, export_animations=True,
                              export_animation_mode='ACTIONS', export_force_sampling=True, export_frame_range=False,
                              export_optimize_animation_size=False, export_skins=True, export_yup=True)
    print("exported", OUT)
