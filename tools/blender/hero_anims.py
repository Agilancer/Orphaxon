# The hero's animations, posed by code in Blender (run through Blender MCP):
#   G = {}; exec(open(r"F:/ORPHAXON/tools/blender/hero_anims.py", encoding="utf-8").read(), G); G["build_all"]()
#
# He is built facing -Y, up +Z, his right hand side (the cannon) toward -X, about 0.82 m tall. Directions below are
# written as (right, forward, up) and turned into world vectors by V().
#
# The game plays two clips at once:
#   a BASE clip for the hips, the lowest spine bone and the legs: stand, run, jump, fall, land, duck
#   an AIM clip for the chest, head and arms: ready and ready_run (the cannon carried, between shots) and the firing poses
#   aim_fwd, aim_dup (45 up), aim_up, aim_ddown (45 down), aim_down
# Every base clip leaves the lowest spine bone at the same tilt, so an aim pose points the cannon the same way
# whatever the legs are doing. A shot's recoil is added by the game. "spin" is the somersault of a moving jump and
# takes the whole body.
import math

import bpy
from mathutils import Matrix, Vector

P = "mixamorig:"
FPS = 30
LEGS = [s + n for s in ("Left", "Right") for n in ("UpLeg", "Leg", "Foot", "ToeBase")]
LOWER = ["Hips", "Spine"] + LEGS
FINGERS = ["LeftHand" + f + str(i) for f in ("Thumb", "Index", "Middle", "Ring", "Pinky") for i in (1, 2, 3)]
UPPER = ["Spine1", "Spine2", "Neck", "Head", "LeftShoulder", "LeftArm", "LeftForeArm", "LeftHand",
         "RightShoulder", "RightArm", "RightForeArm", "LeftPauldron", "RightPauldron"] + FINGERS
PAULDRON_FOLLOW = 0.35    # how much of the upper arm's turn a shoulder plate takes (the rest of it stays with the collar)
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


def chest_base(tilt=CHEST_TILT, yaw=0.0):
    """The lowest spine bone at a set tilt and turn in the world, whatever the hips are doing: the chest rides the
    hips' rise and fall but not their lean, so the cannon keeps its aim."""
    a = math.radians(tilt)
    point("Spine", V(0, math.sin(a), math.cos(a)))
    if yaw:
        turn("Spine", (0, 0, 1), yaw)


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


THUMB = ((0.92, 0.05, -0.38), (0.42, 0.80, -0.42), (-0.12, 0.98, 0.10))   # where the thumb's three bones point in the fist


def left_fingers(amount):
    """The left hand's fingers, from laid out flat (0) to a closed fist (1). Each finger bends most at its middle
    joint, as a finger does. The thumb folds as a thumb does: its root swings a little way in under the palm, and
    its two joints do the rest, laying it across the front of the curled fingers."""
    mw3 = arm().matrix_world.to_3x3()
    bend = (78.0, 100.0, 62.0)
    above = Matrix.Identity(3)
    for n in FINGERS:
        b = pb(n)
        rest = mw3 @ b.bone.matrix_local.to_3x3()
        j = int(n[-1]) - 1
        if "Thumb" in n:
            d = (mw3 @ (b.bone.tail_local - b.bone.head_local)).normalized()
            whole = Matrix.Identity(3).lerp(d.rotation_difference(Vector(THUMB[j]).normalized()).to_matrix(), amount)
            rw = whole if j == 0 else above.inverted() @ whole
            above = whole
        else:
            # each finger curls about its own knuckle line (square to the finger as it lies), so that it rolls up
            # into the palm and does not wind off to one side
            first = arm().data.bones[P + n[:-1] + "1"]
            lay = mw3 @ (first.tail_local - first.head_local)
            rw = Matrix.Rotation(math.radians(bend[j] * amount), 3, Vector((0, 0, 1)).cross(lay).normalized())
        b.rotation_quaternion = (rest.inverted() @ rw @ rest).to_quaternion()
    upd()


def left_hand(direction, palm):
    """Lays the left hand along `direction` with its palm facing `palm` (both in the world): how the hand is
    turned at the wrist is said outright, not left to chance."""
    b = pb("LeftHand")
    mw = arm().matrix_world
    rest = mw.to_3x3() @ b.bone.matrix_local.to_3x3()
    y0 = rest.col[1].normalized()                      # along the hand as modelled, and its palm: down
    p0 = Vector((0, 0, -1))
    p0 = (p0 - y0 * p0.dot(y0)).normalized()
    y1 = Vector(direction).normalized()
    p1 = Vector(palm)
    p1 = (p1 - y1 * p1.dot(y1)).normalized()
    was = Matrix((y0, p0, y0.cross(p0))).transposed()
    now = Matrix((y1, p1, y1.cross(p1))).transposed()
    h = (mw @ b.matrix).translation.copy()
    b.matrix = mw.inverted() @ (Matrix.Translation(h) @ ((now @ was.inverted()) @ rest).to_4x4())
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


def pauldrons():
    """The shoulder plates: each rides its collar bone and goes PAULDRON_FOLLOW of the way with its upper arm, as
    one rigid piece (see rigid_plates)."""
    mw = arm().matrix_world
    mw3 = mw.to_3x3()
    for side in ("Left", "Right"):
        if P + side + "Pauldron" not in arm().pose.bones:
            continue
        turn_of = []
        for n in (side + "Shoulder", side + "Arm"):
            turn_of.append(((mw3 @ pb(n).matrix.to_3x3()) @ (mw3 @ pb(n).bone.matrix_local.to_3x3()).inverted()).to_quaternion())
        q = turn_of[0].slerp(turn_of[1], PAULDRON_FOLLOW)
        b = pb(side + "Pauldron")
        b.rotation_quaternion = (1, 0, 0, 0)
        upd()
        h = (mw @ b.matrix).translation.copy()
        rot = q.to_matrix() @ (mw3 @ b.bone.matrix_local.to_3x3())
        b.matrix = mw.inverted() @ (Matrix.Translation(h) @ rot.to_4x4())
    upd()


def key(frame, bones):
    if "LeftPauldron" in bones:
        pauldrons()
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

STRIDE = 0.24             # how far ahead of and behind him a foot lands and leaves, model units
CONTACT = 0.26            # the share of a run cycle a foot is on the ground (the rest of the time he is in the air)
RUN_FRAMES = 18


def pose_stand(breath=0.0, sink=0.0):
    """Feet apart, one ahead, knees soft, weight a little forward."""
    reset()
    hips((0, -0.008, -0.036 - sink + breath * 0.006), lean=4.0 + sink * 55.0)
    chest_base(6.0 + breath * 1.2)
    leg("Left", (0.0, 0.09, 0.0), out=5)
    leg("Right", (0.0, -0.11, 0.0), out=9)


def stand():
    a = new_action("stand")
    for f, br in ((0, 0.0), (10, 0.5), (20, 1.0), (30, 0.5), (40, 0.0)):
        pose_stand(br)
        key(f, LOWER)
    finish(a, 40, True)


def _smooth(x):
    x = max(0.0, min(1.0, x))
    return x * x * (3.0 - 2.0 * x)


def _through(pts, s):
    """A smooth curve through the points (s, value...) at s: each value eased between its neighbours with the
    slope the points either side of them give."""
    for i in range(len(pts) - 1):
        if s <= pts[i + 1][0] or i == len(pts) - 2:
            p0 = pts[max(i - 1, 0)]
            p1, p2 = pts[i], pts[i + 1]
            p3 = pts[min(i + 2, len(pts) - 1)]
            u = (s - p1[0]) / (p2[0] - p1[0])
            out = []
            for k in range(1, len(p1)):
                m1 = (p2[k] - p0[k]) / (p2[0] - p0[0]) * (p2[0] - p1[0])
                m2 = (p3[k] - p1[k]) / (p3[0] - p1[0]) * (p2[0] - p1[0])
                out.append((2 * u ** 3 - 3 * u ** 2 + 1) * p1[k] + (u ** 3 - 2 * u ** 2 + u) * m1
                           + (-2 * u ** 3 + 3 * u ** 2) * p2[k] + (u ** 3 - u ** 2) * m2)
            return out


def foot_turn(toes):
    """What the ankle must do for the foot to turn `toes` degrees down about the ball of the foot, which stays
    where it is on the ground: how far forward it travels, and how far it rises (a little more if the tip of the
    toes would otherwise go lower than the ball)."""
    mw = arm().matrix_world.to_3x3()
    fb = arm().data.bones[P + "RightFoot"]
    tb = arm().data.bones[P + "RightToeBase"]
    d0 = mw @ (fb.tail_local - fb.head_local)
    t0 = mw @ (tb.tail_local - tb.head_local)
    d = Matrix.Rotation(math.radians(toes), 3, (1, 0, 0)) @ d0
    t = Matrix.Rotation(math.radians(max(0.0, toes) * 0.25), 3, (1, 0, 0)) @ t0
    ball = d0.z - d.z
    return (d.y - d0.y) if toes > 0.0 else 0.0, max(0.0, ball, ball + t0.z - t.z)


TRACK = 0.065             # how far to its own side of his middle line each foot runs, model units (14 cm in the game)
TOE_OFF = 50.0            # degrees the toes point down as the foot leaves the ground
HOP = 0.035               # how far both feet rise with him through each flight, model units


def flight():
    """A foot in the air, from leaving the ground to landing: (share of the flight, forward, up, toes down in
    degrees). It leaves where the push-off left it, trails long behind him with the heel rising, folds heel to
    seat, drives through knee first, reaches out ahead, and is already coming back when it lands."""
    fwd, up = foot_turn(TOE_OFF)
    return [
        (0.00, -STRIDE + fwd, up, TOE_OFF),
        (0.16, -STRIDE - 0.065, 0.19, 80.0),
        (0.36, -0.17, 0.29, 74.0),
        (0.56, 0.07, 0.23, 38.0),
        (0.76, STRIDE + 0.02, 0.16, 6.0),
        (0.91, STRIDE + 0.045, 0.07, -12.0),
        (1.00, STRIDE, 0.0, -14.0),
    ]


def run_foot(ph):
    """Where a foot's ankle is (forward, up, toes down in degrees) at phase ph of the cycle. On the ground the foot
    is carried straight back at one speed, so that at the right playing rate it stays where it was planted: it
    lands heel first, and leaves off the toes, turning about the ball of the foot while the heel peels up. In the
    air it follows flight(), and rises with the rest of him while neither foot is down."""
    if ph < CONTACT:
        s = ph / CONTACT
        toes = -14.0 * (1.0 - s) ** 2 + TOE_OFF * s ** 3
        fwd, up = foot_turn(toes)
        return STRIDE * (1.0 - 2.0 * s) + fwd, up, toes
    x, z, toes = _through(flight(), (ph - CONTACT) / (1.0 - CONTACT))
    lift = -math.cos(4.0 * math.pi * (ph - CONTACT * 0.5))
    return x, z + HOP * max(0.0, lift - 0.07) / 0.93, toes


def pose_run(t):
    """One instant of the run, t in 0..1 round the cycle (the right foot lands at 0, the left at a half). A sprint:
    he leans hard into it, is off the ground for nearly half of every stride and rises through each flight, his
    hips swing and roll with the legs and his chest turns against them."""
    reset()
    swing = math.cos(2.0 * math.pi * (t - CONTACT * 0.5))          # +1 with the right foot under him, -1 the left
    lift = -math.cos(4.0 * math.pi * (t - CONTACT * 0.5))          # lowest over each planted foot, highest in flight
    reach = math.cos(2.0 * math.pi * t)                            # +1 as the right leg reaches ahead and lands
    hips((0, 0.04, -0.056 + 0.042 * lift), lean=19.0 - 2.0 * lift, yaw=10.0 * reach, roll=3.5 * swing)
    chest_base(17.0 - 1.5 * lift, yaw=-7.0 * reach)
    # His legs run under his hips, as a runner's do: the model stands with its feet half a metre apart, and
    # carried into the run that is a straddle. Each foot tracks TRACK to its own side of his middle line, and the
    # knees point the way he is going.
    for side, ph in (("Right", t % 1.0), ("Left", (t + 0.5) % 1.0)):
        x, z, toes = run_foot(ph)
        out = 1.0 if side == "Right" else -1.0
        own = -rest_head(side + "Foot").x            # how far to its own side the foot stands at rest
        leg(side, (out * TRACK - own, x, z), toes=toes, knee=V(out * 0.02, 1, 0.3))


def run():
    a = new_action("run")
    for f in range(RUN_FRAMES + 1):
        pose_run((f % RUN_FRAMES) / RUN_FRAMES)
        key(f, LOWER)
    finish(a, RUN_FRAMES, True)


def pose_push():
    """Leaving the ground: legs driven long, toes last to go."""
    reset()
    hips((0, 0.0, 0.012), lean=5.0)
    chest_base(5.0)
    leg("Left", (0.0, 0.05, 0.03), toes=46)
    leg("Right", (0.0, -0.08, 0.02), toes=52)


def pose_jump():
    """Rising: the near knee drawn up, the far leg trailing."""
    reset()
    hips((0, 0, 0.0), lean=-1.0)
    chest_base(4.0)
    leg("Right", (0.02, 0.13, 0.2), toes=30, knee=V(0.1, 1, 0.5))
    leg("Left", (0.0, -0.08, 0.08), toes=42, knee=V(-0.05, 1, 0.2))


def pose_fall():
    """Coming down: legs apart and bent to take the floor, the same foot ahead as when he stands."""
    reset()
    hips((0, 0, 0.0), lean=5.0)
    chest_base(7.0)
    leg("Left", (-0.01, 0.12, 0.1), toes=16, knee=V(-0.1, 1, 0.3))
    leg("Right", (0.01, -0.1, 0.065), toes=34, knee=V(0.1, 1, 0.1))


def pose_air_down():
    """In the air with the cannon aimed straight down: both legs drawn back and bent, shins trailing, so that
    nothing of him is under the cannon's mouth."""
    reset()
    hips((0, 0, 0.0), lean=10.0)
    chest_base(9.0)
    leg("Right", (0.01, -0.2, 0.2), toes=50, knee=V(0.08, 1, -0.5))
    leg("Left", (-0.01, -0.14, 0.15), toes=42, knee=V(-0.08, 1, -0.5))


def air_down():
    a = new_action("air_down")
    pose_air_down()
    key(0, LOWER)
    key(10, LOWER)
    finish(a, 10, False)


def jump():
    a = new_action("jump")
    pose_push()
    key(0, LOWER)
    key(1, LOWER)
    pose_jump()
    key(5, LOWER)
    key(9, LOWER)
    finish(a, 9, False)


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
    pose_stand(0.0, 0.1)
    key(0, LOWER)
    pose_stand(0.0, 0.135)
    key(2, LOWER)
    pose_stand(0.0, 0.03)
    key(7, LOWER)
    pose_stand(0.0, 0.0)
    key(10, LOWER)
    finish(a, 10, False)


def pose_duck(breath=0.0):
    """The kneel: the near (cannon side) knee down, the far foot planted ahead; his feet near where they stood."""
    reset()
    hips((0, 0.03, -0.268 + breath * 0.004), lean=7.0)
    chest_base(3.0 + breath * 1.0)
    leg("Left", (0.0, 0.15, 0.0), out=4, knee=V(-0.1, 1, 0.5))
    leg("Right", (0.0, -0.17, 0.05), toes=60, knee=V(0.05, 1, -0.9))


def duck():
    a = new_action("duck")
    for f, br in ((0, 0.0), (10, 0.5), (20, 1.0), (30, 0.5), (40, 0.0)):
        pose_duck(br)
        key(f, LOWER)
    finish(a, 40, True)


# ---- the chest, head and arms ------------------------------------------------------------------------------------------

def left_reach(target, pole, hand_dir=None, palm=None, wrist=0.0):
    """The left arm reaches its wrist to the target, the elbow pushed toward the pole. The hand carries on along
    the forearm (bent back `wrist` degrees, or laid along hand_dir if that is given), its palm facing `palm`."""
    two_bone("LeftArm", "LeftForeArm", target, pole)
    fd = (head("LeftHand") - head("LeftForeArm")).normalized()
    d = Vector(hand_dir).normalized() if hand_dir is not None else fd
    if palm is None:
        point("LeftHand", d)
        return
    p = Vector(palm)
    if hand_dir is None and wrist:
        back = -(p - fd * p.dot(fd)).normalized()                  # the back of the hand
        d = (fd * math.cos(math.radians(wrist)) + back * math.sin(math.radians(wrist))).normalized()
    left_hand(d, p)


def fist_tucked(fwd=0.085, drop=-0.215):
    """The off hand a closed fist carried at his side: the forearm hanging a little ahead of the elbow, the wrist
    straight, the palm toward his body and the thumb on top."""
    point("LeftShoulder", V(-1, 0.1, -0.05))
    left_reach(head("LeftArm") + V(-0.035, fwd, drop), V(-0.55, -1, -0.25), palm=V(1, 0.1, 0), wrist=8.0)
    left_fingers(1.0)


def brace(cd, along=0.03, lift=0.074, side=0.0):
    """The off hand laid flat on top of the cannon, behind its middle, fingers across it and a little bent over
    it, palm down on it. If the cannon is out of its reach, a fist at his side instead (a hand hovering short of
    the barrel is worse than none on it)."""
    e = head("RightForeArm")
    c = Vector(cd).normalized()
    up = Vector((0, 0, 1))
    top = up - c * up.dot(c)
    if top.length < 0.2:
        top = V(0, -1, 0) - c * V(0, -1, 0).dot(c)
    top.normalize()
    if side:                                           # round toward his own side of the cannon, where he can reach
        near = V(-1, 0, 0) - c * V(-1, 0, 0).dot(c)
        top = (top * (1.0 - side) + near.normalized() * side).normalized()
    want = e + c * along + top * lift
    left_reach(want, V(-0.6, -0.3, -0.7), hand_dir=c * 0.8 + V(0.6, 0, 0) - top * 0.12, palm=-top)
    if (head("LeftHand") - want).length > 0.022:
        fist_tucked()
        return False
    left_fingers(0.22)
    return True


def _mix(a, b, k):
    return (a * (1.0 - k) + b * k).normalized()


def pose_aim(kind, breath=0.0, sw=0.0, t=0.0):
    """The upper body for one aim, built over the standing legs (ready_run: over the run itself at t).

    ready      between shots: the cannon carried level and well out ahead of his chest, the off fist at his side
    ready_run  sprinting between shots: both arms pump against the legs, the cannon swinging from low behind his
               hip to up ahead of his chest, the off fist the other way; his head stays up, looking ahead
    fwd, dup, ddown   firing: the cannon brought up and out along the aim at upper-chest height, the elbow a
               little bent, its shoulder leading slightly, the head lowered a touch toward it, the off hand flat on
               top of it (after a reference the client gave, taken less far at his word)
    up, down   the elbow held out ahead of him and the cannon upright from it, clear in front of his visor; or
               hanging straight down from it, clear of his chest and legs"""
    z = (0, 0, 1)
    b = breath
    if kind == "ready_run":
        pose_run(t)
        pump = -math.cos(2.0 * math.pi * t)     # +1 as the left leg reaches ahead: cannon arm forward, off arm back
        k = 0.5 + 0.5 * pump
        # the chest turns further against the hips, with the arms
        turn("Spine1", z, 4.0 * pump)
        turn("Spine2", z, 5.0 * pump)
        pitch("Spine1", 1)
        pitch("Spine2", 2)
        point("RightShoulder", _mix(V(1, -0.1, -0.08), V(1, 0.4, 0.04), k))
        point("RightArm", _mix(V(0.2, -0.5, -0.86), V(0.16, 0.6, -0.78), k))
        point("RightForeArm", _mix(V(0.05, 0.9, -0.44), V(-0.08, 0.88, 0.46), k))
        point("LeftShoulder", _mix(V(-1, 0.35, 0.02), V(-1, -0.12, -0.06), k))
        la = head("LeftArm")
        # the elbow stays bent, as a runner's does: the fist comes up in front of his chest and back to his hip
        fist = (la + V(-0.02, 0.135, -0.045)) * (1.0 - k) + (la + V(-0.06, -0.085, -0.185)) * k
        left_reach(fist, V(-0.5, -1, -0.45), palm=V(1, 0.1, 0), wrist=6.0)       # a fist, thumb on top, wrist straight
        left_fingers(1.0)
        # the head up out of the lean, looking where he is going
        pitch("Neck", -8)
        pitch("Head", -9)
        return
    pose_stand()
    if kind == "ready":
        pitch("Spine1", 2 + 1.0 * b)
        pitch("Spine2", 3 + 0.8 * b)
        point("RightShoulder", V(1, 0.22, -0.06 + 0.07 * b))
        point("RightArm", V(0.2, 0.38, -0.9))
        point("RightForeArm", V(0.03, 1.0, 0.05 + 0.04 * b))
        fist_tucked()
        point("LeftShoulder", V(-1, 0.1, -0.05 + 0.07 * b))
        pitch("Neck", 3)
        pitch("Head", 2 - 1.0 * b)
    elif kind == "fwd":
        turn("Spine1", z, 9)
        turn("Spine2", z, 9)
        pitch("Spine1", 3)
        pitch("Spine2", 4)
        point("RightShoulder", V(1, 0.3, 0.14))
        point("RightArm", V(-0.15, 0.82, -0.56))
        cd = V(-0.05, 1.0, 0.0)
        point("RightForeArm", cd)
        point("LeftShoulder", V(-1, 0.7, 0.05))
        brace(cd)
        turn("Neck", z, -5)
        turn("Head", z, -4)
        pitch("Neck", 4)
        pitch("Head", 3)
    elif kind == "dup":
        turn("Spine1", z, 9)
        turn("Spine2", z, 9)
        pitch("Spine1", -4)
        pitch("Spine2", -5)
        # the elbow ahead of his chest and below his chin, so the cannon rises from under his visor and not
        # across it
        point("RightShoulder", V(1, 0.5, 0.1))
        point("RightArm", V(-0.15, 0.85, -0.3))
        cd = V(-0.04, 0.707, 0.707)
        point("RightForeArm", cd)
        point("LeftShoulder", V(-1, 0.7, 0.2))
        brace(cd)
        turn("Neck", z, -5)
        turn("Head", z, -4)
        pitch("Neck", -8)
        pitch("Head", -11)
    elif kind == "up":
        # the cannon's shoulder brought round ahead, the elbow out in front of him at shoulder height and the
        # cannon upright from it: the arm stands clear in front of his visor, whichever side he is seen from, and
        # its shoulder plate stays down off the helmet
        turn("Spine1", z, 7)
        turn("Spine2", z, 7)
        pitch("Spine1", -2)
        pitch("Spine2", -3)
        point("RightShoulder", V(1, 0.8, 0.1))
        point("RightArm", V(0.05, 1.0, 0.3))
        point("RightForeArm", V(0.0, 0.03, 1.0))
        fist_tucked(0.13, -0.19)
        pitch("Neck", -9)
        pitch("Head", -11)
    elif kind == "ddown":
        turn("Spine1", z, 9)
        turn("Spine2", z, 9)
        pitch("Spine1", 7)
        pitch("Spine2", 8)
        point("RightShoulder", V(1, 0.35, -0.02))
        point("RightArm", V(-0.12, 0.72, -0.68))
        cd = V(0.04, 0.707, -0.707)
        point("RightForeArm", cd)
        point("LeftShoulder", V(-1, 0.7, -0.08))
        brace(cd, side=0.5)
        turn("Neck", z, -4)
        turn("Head", z, -4)
        pitch("Neck", 9)
        pitch("Head", 11)
    elif kind == "down":
        # bent forward over the cannon, its shoulder brought round ahead and the elbow held out in front of him:
        # the cannon hangs straight down clear of his chest, its mouth below his hips with nothing of him round it
        # (in the air his legs are drawn back: air_down)
        turn("Spine1", z, 6)
        turn("Spine2", z, 6)
        pitch("Spine1", 9)
        pitch("Spine2", 10)
        point("RightShoulder", V(1, 0.8, -0.15))
        point("RightArm", V(0.08, 0.95, -0.4))
        point("RightForeArm", V(0.0, 0.03, -1.0))
        fist_tucked(0.1, -0.17)
        pitch("Neck", 11)
        pitch("Head", 16)


def ready():
    a = new_action("ready")
    for f, br in ((0, 0.0), (10, 0.5), (20, 1.0), (30, 0.5), (40, 0.0)):
        pose_aim("ready", br)
        key(f, UPPER)
    finish(a, 40, True)


def ready_run():
    """The arms and chest of the sprint, the same length as the run and in step with it."""
    a = new_action("ready_run")
    for f in range(RUN_FRAMES + 1):
        t = (f % RUN_FRAMES) / RUN_FRAMES
        pose_aim("ready_run", t=t)
        key(f, UPPER)
    finish(a, RUN_FRAMES, True)


def aim(kind):
    a = new_action("aim_" + kind)
    pose_aim(kind)
    key(0, UPPER)
    key(10, UPPER)
    finish(a, 10, False)


# ---- the somersault ----------------------------------------------------------------------------------------------------

def spin():
    """A closed ball turning forward about its own middle, once every 12 frames: knees to the chest, heels to the
    seat, the cannon folded across the shins and the off fist on them."""
    a = new_action("spin")
    reset()
    lean0 = 20.0
    hips((0, 0, 0.0), lean=lean0)
    for n, d in (("Spine", 26), ("Spine1", 26), ("Spine2", 24), ("Neck", 18), ("Head", 20)):
        pitch(n, d)
    # knees forward into the chest, heels drawn up under the seat
    leg("Right", (0.03, -0.01, 0.365), toes=52, knee=V(0.18, 1, 0.22))
    leg("Left", (-0.03, -0.03, 0.355), toes=54, knee=V(-0.18, 1, 0.22))
    # the cannon folded down across the front of his shins, the off fist on the far shin
    point("RightShoulder", V(1, 0.35, -0.25))
    point("RightArm", V(0.3, 0.35, -0.88))
    point("RightForeArm", V(-0.85, 0.3, -0.42))
    point("LeftShoulder", V(-1, 0.4, -0.25))
    shin = (head("LeftLeg") + head("LeftFoot")) * 0.5
    left_reach(shin + V(-0.07, 0.04, 0.0), V(-1, -0.3, -0.4))
    left_fingers(1.0)
    local = {b.name: b.rotation_quaternion.copy() for b in arm().pose.bones if b.name != P + "Hips"}
    # the middle of the ball: the mean of its joints, so that it turns in place
    pts = [head(n) for n in ("Hips", "Spine2", "Head", "LeftLeg", "RightLeg", "LeftFoot", "RightFoot", "RightForeArm")]
    c = sum(pts, Vector()) / len(pts)
    h0 = head("Hips").copy()
    rest = rest_head("Hips")
    n = 12
    bones = LOWER + UPPER
    for f in range(n + 1):
        ang = 360.0 * f / n
        reset()
        for name, q in local.items():
            arm().pose.bones[name].rotation_quaternion = q
        pos = c + Matrix.Rotation(math.radians(ang), 3, (1, 0, 0)) @ (h0 - c)
        off = pos - rest
        hips((-off.x, -off.y, off.z), lean=lean0 + ang)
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
    air_down()
    land()
    duck()
    ready()
    ready_run()
    for k in ("fwd", "dup", "up", "ddown", "down"):
        aim(k)
    spin()
    arm().animation_data.action = None
    reset()
    print("clips:", sorted(a.name for a in bpy.data.actions))


def show(base, aim_kind=None, frame=0, kick=0.0):
    """Poses him as the game would: a base clip's frame with an aim over it. For looking at."""
    fn = {"stand": pose_stand, "duck": pose_duck, "jump": pose_jump, "fall": pose_fall, "push": pose_push,
          "air_down": pose_air_down}
    if base == "run" and aim_kind == "ready_run":
        pose_aim("ready_run", t=frame / RUN_FRAMES)       # made over the run itself
        return
    if aim_kind:
        t = frame / RUN_FRAMES
        pose_aim(aim_kind, 0.0, math.cos(2.0 * math.pi * t))
        up = {n: pb(n).rotation_quaternion.copy() for n in UPPER}
    if base == "run":
        pose_run(frame / RUN_FRAMES)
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

SOURCE = r"F:/ORPHAXON/assets/hero/source/orphaxon.glb"
OUT = r"F:/ORPHAXON/assets/hero/hero.glb"


def remove_right_hand():
    """He has no right hand: the cannon is his forearm. Its hand and finger bones go, and what they moved is given
    to the forearm, so the cannon is one rigid piece."""
    me = bpy.data.objects.get("Hero") or [o for o in bpy.data.objects if o.type == 'MESH' and len(o.vertex_groups) > 10][0]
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


def straighten():
    """The model comes with its skeleton turned on its side under three empty parents (its own "up" is not up). The
    turn is taken off the parents and put into the bones and the mesh themselves, so that the skeleton's own space
    is the world's: x across him, z up, as everything that poses him here and turns him in the game expects."""
    a = arm()
    me = bpy.data.objects["Hero"]
    for o in (me, a):
        mw = o.matrix_world.copy()
        o.parent = None
        o.matrix_world = mw
    for junk in [o for o in bpy.data.objects if o.type == 'EMPTY' and o.name in ("Node_0", "node_0", "RootNode")]:
        bpy.data.objects.remove(junk)
    bpy.ops.object.select_all(action='DESELECT')
    for o in (a, me):
        o.hide_set(False)
        o.select_set(True)
    bpy.context.view_layer.objects.active = a
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    me.parent = a
    me.matrix_parent_inverse = a.matrix_world.inverted()
    if not any(m.type == 'ARMATURE' for m in me.modifiers):
        me.modifiers.new("Armature", 'ARMATURE').object = a
    upd()


def rigid_plates():
    """The model is a body with separate pieces of armour on it, and as rigged each piece is skinned across two or
    three bones, so a plate bends and smears when the joint under it turns. Every separate piece but the body and
    the left hand is given to one bone, whole: the bone that already moved most of it. The two shoulder plates get
    bones of their own (pauldrons), so that they can ride between the collar and the upper arm."""
    a = arm()
    me = bpy.data.objects["Hero"]
    mesh = me.data
    # the pieces: points joined by an edge, or standing in the same place (the mesh is split along its picture's seams)
    parent = list(range(len(mesh.vertices)))

    def find(i):
        while parent[i] != i:
            parent[i] = parent[parent[i]]
            i = parent[i]
        return i

    for e in mesh.edges:
        ra, rb = find(e.vertices[0]), find(e.vertices[1])
        if ra != rb:
            parent[ra] = rb
    at = {}
    for v in mesh.vertices:
        k = (round(v.co.x, 5), round(v.co.y, 5), round(v.co.z, 5))
        if k in at:
            ra, rb = find(v.index), find(at[k])
            if ra != rb:
                parent[ra] = rb
        else:
            at[k] = v.index
    pieces = {}
    for v in mesh.vertices:
        pieces.setdefault(find(v.index), []).append(v.index)
    pieces = sorted(pieces.values(), key=len, reverse=True)
    names = {g.index: g.name for g in me.vertex_groups}
    # the shoulder plates' bones
    bpy.context.view_layer.objects.active = a
    bpy.ops.object.mode_set(mode='EDIT')
    for side in ("Left", "Right"):
        if P + side + "Pauldron" not in a.data.edit_bones:
            eb = a.data.edit_bones.new(P + side + "Pauldron")
            joint = a.data.edit_bones[P + side + "Arm"].head.copy()
            eb.head = joint
            eb.tail = joint + Vector((0, 0, 0.06))
            eb.parent = a.data.edit_bones[P + side + "Shoulder"]
    bpy.ops.object.mode_set(mode='OBJECT')
    for side in ("Left", "Right"):
        if P + side + "Pauldron" not in me.vertex_groups:
            me.vertex_groups.new(name=P + side + "Pauldron")
    mw = me.matrix_world
    joints = {side: a.matrix_world @ a.data.bones[P + side + "Arm"].head_local for side in ("Left", "Right")}
    from mathutils.kdtree import KDTree
    done = []                                          # (points, bone) of the big pieces, for the small ones to find
    for i, piece in enumerate(pieces[1:], 1):
        if len(piece) < 300:
            continue
        total = {}
        centre = Vector()
        for vi in piece:
            centre += mw @ mesh.vertices[vi].co
            for g in mesh.vertices[vi].groups:
                total[names[g.group]] = total.get(names[g.group], 0.0) + g.weight
        centre /= len(piece)
        lead = max(total, key=total.get)
        if sum(w for n, w in total.items() if "LeftHand" in n) > 0.3 * len(piece):
            continue                                   # the hand: its fingers bend
        to = lead
        if lead in (P + "Hips", P + "Spine", P + "Spine1") and total[lead] < 0.5 * len(piece):
            to = P + "Spine"                           # what hangs at his waist: both sides alike
        for side in ("Left", "Right"):
            near = (centre - joints[side]).length < 0.09
            if near and len(piece) > 800 and (side + "Arm" in lead or side + "Shoulder" in lead):
                to = P + side + "Pauldron"
        for vi in piece:
            for g in list(mesh.vertices[vi].groups):
                me.vertex_groups[g.group].remove([vi])
        me.vertex_groups[to].add(piece, 1.0, 'REPLACE')
        done.append((piece, to))
        if len(piece) > 300:
            print("piece of %5d points at (%.2f, %.2f, %.2f): whole to %s (was %d%% its)" % (
                len(piece), centre.x, centre.y, centre.z, to.replace(P, ""), round(100 * total.get(lead, 0) / len(piece))))
    # the small pieces (studs, clasps): each goes whole with the big piece it sits on; one that sits on none of
    # them (it is on the body's own skin) is left skinned as it came
    tree = KDTree(sum(len(pc) for pc, to in done))
    owner = []
    for pc, to in done:
        for vi in pc:
            tree.insert(mesh.vertices[vi].co, len(owner))
            owner.append(to)
    tree.balance()
    moved = 0
    for piece in pieces[1:]:
        if len(piece) >= 300:
            continue
        votes = {}
        for vi in piece:
            co, idx, dist = tree.find(mesh.vertices[vi].co)
            if dist < 0.004:
                votes[owner[idx]] = votes.get(owner[idx], 0) + 1
        if not votes or max(votes.values()) < 0.25 * len(piece):
            continue
        to = max(votes, key=votes.get)
        for vi in piece:
            for g in list(mesh.vertices[vi].groups):
                me.vertex_groups[g.group].remove([vi])
        me.vertex_groups[to].add(piece, 1.0, 'REPLACE')
        moved += 1
    print("small pieces made fast to a plate:", moved)


def cannon_bone():
    """Lays the right forearm's bone along the cannon's barrel. As rigged it points at where a hand would be, 14
    degrees off the barrel, and everything that aims the cannon aims this bone. The barrel's line is taken from
    the model: the middles of its cross-sections toward the mouth. Returns the middle of the cannon's mouth in the
    bone's own space, for the game (hero.gd MOUTH)."""
    import numpy as np
    me = bpy.data.objects["Hero"]
    a = arm()
    gi = me.vertex_groups[P + "RightForeArm"].index
    pts = np.array([list(me.matrix_world @ v.co) for v in me.data.vertices
                    if any(g.group == gi and g.weight > 0.95 for g in v.groups)])
    far = pts[:, 0].min()                              # the cannon reaches out along -x in the rest pose
    mids = []
    for x0 in np.arange(far + 0.005, far + 0.095, 0.01):
        sl = pts[(pts[:, 0] >= x0) & (pts[:, 0] < x0 + 0.01)]
        mids.append([x0 + 0.005, (sl[:, 1].min() + sl[:, 1].max()) / 2, (sl[:, 2].min() + sl[:, 2].max()) / 2])
    mids = np.array(mids)
    c = mids.mean(axis=0)
    axis = np.linalg.svd(mids - c)[2][0]
    if axis[0] > 0:
        axis = -axis
    proj = pts @ axis
    tip = pts[proj > proj.max() - 0.006]
    mouth = c + axis * ((tip @ axis).mean() - c @ axis)
    bpy.context.view_layer.objects.active = a
    bpy.ops.object.mode_set(mode='EDIT')
    eb = a.data.edit_bones[P + "RightForeArm"]
    length = eb.length
    eb.tail = eb.head + (a.matrix_world.inverted().to_3x3() @ Vector(axis)) * length
    bpy.ops.object.mode_set(mode='OBJECT')
    fa = a.data.bones[P + "RightForeArm"]
    loc = (a.matrix_world @ fa.matrix_local).inverted() @ Vector(mouth)
    print("cannon's mouth in the forearm bone's space:", tuple(round(v, 4) for v in loc))
    return loc


def from_source():
    """The whole road: the model as it was given, to the file the game loads."""
    bpy.ops.wm.read_homefile(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=SOURCE)
    bpy.data.objects[[o.name for o in bpy.data.objects if o.type == 'MESH' and len(o.vertex_groups) > 10][0]].name = "Hero"
    straighten()
    remove_right_hand()
    rigid_plates()
    cannon_bone()
    build_all()
    export()


def export():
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
