# Makes the game's enemies (assets/kit/enemies) from the rigged models in "!@ TRIPO MODELS/Kit/enemies".
#
#   blender -b --factory-startup --python tools/blender/kit_enemies.py -- crawler dropper ...     (no names: all)
#
# Each keeps its mesh, skeleton and moves. It is brought to its size in metres and turned to face the camera, as the hero
# is, its origin on the ground between its feet (the flyer's in its own middle); it gets a picture of what glows, and is
# written in the plain form Godot reads. Moves that go round are named with "-loop", which Godot takes off again.
# A walk is made to stay on the spot, as the game moves the enemy itself; how fast it walked is in the .json ("speed",
# metres a second), so that its feet can be made not to slide. Skin that hangs on the wrong bone (a toe of one foot that
# follows another foot) is put right.
# In an open Blender it works in a scene of its own and leaves everything else there alone, other models' moves too:
#   import kit_enemies, kit_queue; kit_queue.run([(kit_enemies.build, "crawler")], "<log file>")

import bpy
import json
import math
import os
import sys
import numpy as np
from mathutils import Matrix

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit  # noqa: E402
import kit_burrower  # noqa: E402
import kit_borer  # noqa: E402

FPS = 30
EYES = (50, 110, 0.55, 0.45)           # yellow to green
WALK = {"walk": "walk-loop"}
MAN = {"walk": "walk-loop", "slash": "slash", "hurt": "downed-loop"}         # ("hurt" is one who sits there wounded)
ENEMIES = {
    "crawler": dict(src="enemies/15 Crawler v2 (rigged, walk)", size=("h", 1.3), moves=WALK, glow=([EYES], 2.0)),
    "dropper": dict(src="enemies/16 Dropper (rigged)", size=("h", 1.1), moves={}, glow=([EYES], 2.0)),
    "flyer": dict(src="enemies/17 Flyer v3 (rigged)", size=("w", 2.2), moves={}, middle=True, glow=([EYES], 2.5)),
    "husk": dict(src="enemies/18 Husk (rigged, walk idle hurt)", size=("h", 1.85),
                 moves={"walk": "walk-loop", "idle": "idle-loop", "hurt": "downed-loop"}, glow=([EYES, kit.BLUE], 2.0)),
    "leaper": dict(src="enemies/39 Leaper (rigged)", size=("h", 1.5), moves=WALK, glow=([EYES], 2.0)),
    "burrower": dict(src="40 Burrower bent (meshopt)", make=kit_burrower.make, size=("d", 4.4),
                     moves={"idle": "idle-loop", "slither": "slither-loop", "burst": "burst"}, glow=([], 1.0)),
    "brute": dict(src="enemies/41 Brute (rigged)", size=("h", 2.5), moves=MAN, glow=([EYES], 1.5)),
    "boss": dict(src="enemies/42 Boss (rigged)", size=("h", 4.2), moves=MAN, glow=([(50, 135, 0.55, 0.45)], 2.5)),
    "stalker": dict(src="enemies/70 Stalker (rigged)", size=("h", 1.45), moves=WALK, glow=([EYES, (14, 50, 0.7, 0.6)], 2.0)),
    "beetle": dict(src="enemies/72 Beetle (rigged)", size=("h", 1.45), moves=WALK, glow=([EYES, (14, 50, 0.7, 0.6)], 2.0)),
    "lampmother": dict(src="enemies/74 Lampmother (rigged)", size=("h", 4.8), moves=WALK, glow=([(20, 60, 0.62, 0.55)], 2.4)),
    "borer": dict(src="75 Borer (meshopt)", make=kit_borer.make, size=("d", 12.0), middle=True, moves={}, glow=([], 1.0)),
    "titan": dict(src="enemies/77 Titan (rigged)", size=("h", 5.2), glow=([(16, 60, 0.62, 0.55)], 2.4),
                  moves={"walk": "walk-loop", "idle": "idle-loop", "slash": "slash", "pitch": "throw"}),
}


def skin(o):
    """Where the mesh's points are in the world, the skeleton at rest."""
    co = kit.coords(o.data)
    m = np.array(o.matrix_world, np.float32)
    return co @ m[:3, :3].T + m[:3, 3]


def curves(act):
    for layer in act.layers:
        for strip in layer.strips:
            for bag in strip.channelbags:
                yield from bag.fcurves


def play(arm, act):
    ad = arm.animation_data_create()
    for t in ad.nla_tracks:
        t.mute = True
    ad.action = act
    ad.action_slot = act.slots[0]


def stay(arm, act):
    """A walk that travels, kept on the spot: what its hips gain from the first to the last frame is taken out evenly.
    Returns how far it went a second, in metres."""
    play(arm, act)
    f0, f1 = act.frame_range
    sc = bpy.context.scene
    was = None
    for f in (f0, f1):
        sc.frame_set(int(round(f)))
        now = {b.name: arm.matrix_world @ b.head for b in arm.pose.bones}
        was = was or now
    movers = {c.data_path.split('"')[1] for c in curves(act) if c.data_path.endswith("location")}
    # the first bone down the chain that has gone somewhere takes all the others along
    for b in arm.pose.bones:
        went = now[b.name] - was[b.name]
        went.z = 0
        if b.name in movers and went.length > 0.1:
            break
    else:
        return 0.0
    turn = (arm.matrix_world.to_3x3() @ b.bone.matrix_local.to_3x3()).inverted()     # (those above it stand still)
    per = turn @ went / (f1 - f0)
    for c in curves(act):
        if c.data_path.endswith("location") and c.data_path.split('"')[1] == b.name:
            for k in c.keyframe_points:
                d = per[c.array_index] * (k.co[0] - f0)
                k.co[1] -= d
                k.handle_left[1] -= d
                k.handle_right[1] -= d
            c.update()
    return went.length / ((f1 - f0) / FPS)


class Hide:
    """The skin of a rigged model as arrays: where it is at rest, and how much each bone has of each point. Points that
    lie on one another (the mesh is split along the seams of its picture) count as one."""

    def __init__(self, mesh, arm):
        self.mesh, self.arm = mesh, arm
        self.names = [b.name for b in arm.data.bones]
        at = {g.index: self.names.index(g.name) for g in mesh.vertex_groups if g.name in self.names}
        w = np.zeros((len(mesh.data.vertices), len(self.names)))
        for v in mesh.data.vertices:
            for g in v.groups:
                if g.group in at:
                    w[v.index, at[g.group]] = g.weight
        w /= np.maximum(w.sum(1), 1e-9)[:, None]
        m = np.array(arm.matrix_world.inverted() @ mesh.matrix_world)
        co = kit.coords(mesh.data) @ m[:3, :3].T + m[:3, 3]
        size = float((co.max(0) - co.min(0)).max())
        _, one, self.same = np.unique(np.round(co / size * 1e5).astype(np.int64), axis=0, return_index=True, return_inverse=True)
        self.same = self.same.ravel()
        self.co, self.w = co[one], w[one]
        e = np.empty(len(mesh.data.edges) * 2, np.int32)
        mesh.data.edges.foreach_get("vertices", e)
        e = np.sort(self.same[e].reshape(-1, 2), 1)
        self.e = np.unique(e[e[:, 0] != e[:, 1]], axis=0)
        self.size = float((self.co.max(0) - self.co.min(0)).max())

    def poses(self, acts, n=13):
        out = []
        for act in acts:
            play(self.arm, act)
            for f in np.linspace(*act.frame_range, n):
                bpy.context.scene.frame_set(int(f))
                out.append(np.array([np.array(self.arm.pose.bones[b].matrix @ self.arm.data.bones[b].matrix_local.inverted())
                                     for b in self.names]))
        return out

    def torn(self, poses, w):
        """Which edges are pulled to more than twice their length and by more than a hundredth of the whole size."""
        a, b = self.e.T
        rest = np.linalg.norm(self.co[a] - self.co[b], axis=1)
        h = np.concatenate([self.co, np.ones((len(self.co), 1))], 1)
        bad = np.zeros(len(a), bool)
        for p in poses:
            q = np.einsum("nb,bij,nj->ni", w, p, h, optimize=True)[:, :3]
            d = np.linalg.norm(q[a] - q[b], axis=1)
            bad |= (d > 2 * rest) & (d - rest > 0.01 * self.size)
        return bad

    def reach(self):
        """How far each point is from each bone: from the line to the bones that follow it."""
        out = np.full((len(self.co), len(self.names)), 1e9)
        for i, n in enumerate(self.names):
            b = self.arm.data.bones[n]
            a = np.array(b.head_local)
            ends = [np.array(c.head_local) for c in b.children]
            if not ends:
                ends = [a + (np.array(b.tail_local) - a) * min(1, 0.04 * self.size / max(b.length, 1e-6))]
            for z in ends:
                d = z - a
                t = np.clip(((self.co - a) @ d) / max(float(d @ d), 1e-12), 0, 1)
                out[:, i] = np.minimum(out[:, i], np.linalg.norm(self.co - a - t[:, None] * d, axis=1))
        return out

    def mend(self, poses):
        """Points near a tear let go of bones that are much farther off than the nearest, and their weights are evened
        out with their neighbours'. Kept only as far as it helps."""
        w, best = self.w.copy(), self.w
        first = least = int(self.torn(poses, w).sum())
        used = self.w.max(0) > 0
        far = self.reach()
        far[:, ~used] = 1e9
        a, b = self.e.T
        n = len(self.co)
        for turn in range(12):
            bad = self.torn(poses, w)
            near = np.zeros(n, bool)
            near[self.e[bad].ravel()] = True
            for _ in range(3):
                near[a] |= near[b]
                near[b] |= near[a]
            close = far.min(1)
            loose = [(2.0, 0.05), (1.6, 0.03), (1.3, 0.02)][min(turn // 3, 2)]
            wrong = near[:, None] & (w > 0) & (far > loose[0] * close[:, None] + loose[1] * self.size)
            w = np.where(wrong, 0, w)
            lost = w.sum(1) < 0.15
            w[lost] = 0
            w[lost, far[lost].argmin(1)] = 1
            w /= w.sum(1)[:, None]
            for _ in range(3):
                total, count = np.zeros_like(w), np.zeros(n)
                np.add.at(total, a, w[b])
                np.add.at(total, b, w[a])
                np.add.at(count, a, 1)
                np.add.at(count, b, 1)
                even = total / np.maximum(count, 1)[:, None]
                w[near] = 0.5 * w[near] + 0.5 * even[near]
            left = int(self.torn(poses, w).sum())
            if left < least:
                least, best = left, w.copy()
            if left == 0:
                break
        if best is not self.w:
            keep = np.argsort(-best, 1)[:, :4]                # four bones a point, as Godot has it
            four = np.zeros_like(best)
            np.put_along_axis(four, keep, np.take_along_axis(best, keep, 1), 1)
            four /= four.sum(1)[:, None]
            changed = np.abs(four - self.w).max(1) > 1e-4
            groups = [self.mesh.vertex_groups.get(x) or self.mesh.vertex_groups.new(name=x) for x in self.names]
            for v in np.flatnonzero(changed[self.same]):
                k = self.same[v]
                for g in groups:
                    g.remove([int(v)])
                for i in np.flatnonzero(four[k] > 0):
                    groups[i].add([int(v)], float(four[k, i]), "REPLACE")
            least = int(self.torn(poses, four).sum())
        kit.log("skin that tears in its moves: %d edges -> %d" % (first, least))


def build(key):
    cfg = ENEMIES[key]
    sc = kit.workshop()
    sc.render.fps = FPS
    others = set(bpy.data.actions)                        # moves of whatever else is open
    bpy.ops.import_scene.gltf(filepath=os.path.join(kit.SRC, cfg["src"] + ".glb"))
    if "make" in cfg:
        mesh = next(o for o in sc.objects if o.type == "MESH")
        kit.weld(mesh)
        # (Tripo's exports face +X, the kit's pieces -Y)
        mesh.matrix_world = Matrix.Rotation(-math.pi / 2, 4, "Z") @ mesh.matrix_world
        bpy.context.view_layer.update()
        arm = cfg["make"](mesh)
        arm.matrix_world = Matrix.Rotation(math.pi / 2, 4, "Z")
    else:
        arm = next(o for o in sc.objects if o.type == "ARMATURE")
        for o in {b.custom_shape for b in arm.pose.bones if b.custom_shape}:
            bpy.data.objects.remove(o)
        mesh = next(o for o in sc.objects if o.type == "MESH")
    arm.data.pose_position = "REST"
    bpy.context.view_layer.update()
    # Tripo's rigged exports face +X; the kit faces the camera (-Y here, +Z in Godot)
    arm.matrix_world = Matrix.Rotation(-math.pi / 2, 4, "Z") @ arm.matrix_world
    bpy.context.view_layer.update()
    co = skin(mesh)
    lo, hi = co.min(0), co.max(0)
    s = cfg["size"][1] / float((hi - lo)["wdh".index(cfg["size"][0])])
    mid = (lo + hi) / 2
    at = (float(mid[0]), float(mid[1]), float(mid[2] if cfg.get("middle") else lo[2]))
    arm.matrix_world = Matrix.Scale(s, 4) @ Matrix.Translation([-a for a in at]) @ arm.matrix_world
    bpy.context.view_layer.update()
    co = skin(mesh)
    lo, hi = co.min(0), co.max(0)
    arm.name = key
    mesh.name = mesh.data.name = key + "_body"
    arm.data.pose_position = "POSE"
    acts = [a for a in bpy.data.actions if a not in others and a.slots]
    speed = {}
    for act in acts:
        if act.name.split("_")[0].split(".")[0].split(":")[-1] == "walk":
            went = stay(arm, act)
            if went:                                      # (some came walking on the spot: how fast is not known then)
                speed["walk"] = round(went, 2)
    if acts and "make" not in cfg:
        hide = Hide(mesh, arm)
        hide.mend(hide.poses(acts))
    if arm.animation_data:
        arm.animation_data.action = None
    sc.frame_set(0)
    for b in arm.pose.bones:
        b.matrix_basis.identity()

    folder = os.path.join(kit.OUT, "enemies", key)
    os.makedirs(folder, exist_ok=True)
    colour, normal, orm = kit.pictures(mesh.data.materials[0])
    for kind, img in (("basecolor", colour), ("normal", normal), ("orm", orm)):
        pic = os.path.join(folder, "%s_%s.jpg" % (key, kind))
        if img.size[0] == kit.PX and img.packed_file.data[:2] == bytes([0xFF, 0xD8]):     # a JPEG
            kit.keep(img, pic)
        else:
            kit.enlarge(img, pic)
    spans, strength = cfg["glow"]
    share = 0.0
    if spans:
        g, share = kit.glow(kit.read(colour), spans)
        kit.write(g, os.path.join(folder, key + "_glow.jpg"), quality=88)
        del g
    mat = kit.material(key, folder, bool(spans), strength)
    mesh.data.materials.clear()
    mesh.data.materials.append(mat)

    moves, kept = {}, {}
    for act in [a for a in bpy.data.actions if a not in others]:
        name = next((m for m in cfg["moves"] if act.name.split("_")[0].split(".")[0].split(":")[-1] == m), None)
        if name is None:
            kit.log(key, "leaves out the move", act.name)
            bpy.data.actions.remove(act)
            continue
        act.name = cfg["moves"][name]                     # (it may get a number, if another model has one of that name)
        kept[name] = act
        moves[name] = round((act.frame_range[1] - act.frame_range[0]) / FPS, 2)
    if set(moves) != set(cfg["moves"]):
        raise RuntimeError("%s: moves %s, expected %s" % (key, sorted(moves), sorted(cfg["moves"])))
    # the exporter is given this skeleton's own moves, one to a track, and told to look no further
    ad = arm.animation_data_create()
    ad.action = None
    for t in list(ad.nla_tracks):
        ad.nla_tracks.remove(t)
    for name, act in kept.items():
        strip = ad.nla_tracks.new()
        strip.name = cfg["moves"][name]
        strip = strip.strips.new(act.name, int(act.frame_range[0]), act)
        strip.action_slot = act.slots[0]
    kit.remember()
    kit.only([arm, mesh], arm)
    bpy.ops.export_scene.gltf(filepath=os.path.join(folder, key + ".gltf"), export_format="GLTF_SEPARATE",
                              use_selection=True, use_active_scene=True, export_animations=bool(moves),
                              export_animation_mode="ACTIONS", export_anim_single_armature=False,
                              export_yup=True, export_image_format="AUTO", export_keep_originals=True)
    with open(os.path.join(folder, key + ".gltf"), encoding="utf-8") as f:
        made = json.load(f)
    names = {act.name: cfg["moves"][name] for name, act in kept.items()}
    for a in made.get("animations", []):
        a["name"] = names[a["name"]]
    if len(made.get("animations", [])) != len(moves):
        raise RuntimeError("%s: %d moves written, expected %d" % (key, len(made.get("animations", [])), len(moves)))
    with open(os.path.join(folder, key + ".gltf"), "w", encoding="utf-8", newline="") as f:
        json.dump(made, f, separators=(",", ":"))
    kit.imports(folder, key)
    game = {n: cfg["moves"][n].replace("-loop", "") for n in moves}                  # as Godot will call them
    info = dict(triangles=len(mesh.data.polygons), bones=len(arm.data.bones), moves={game[n]: t for n, t in moves.items()},
                loops=sorted(game[n] for n in moves if cfg["moves"][n].endswith("-loop")), speed=speed,
                size=[round(float(v), 2) for v in (hi - lo)[[0, 2, 1]]],
                low=[round(float(v), 2) for v in (lo[0], lo[2], -hi[1])],
                high=[round(float(v), 2) for v in (hi[0], hi[2], -lo[1])])
    with open(os.path.join(folder, key + ".json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump({key: info}, f, indent=1)
        f.write("\n")
    kit.log(key, info, "glowing %.2f%% of the picture" % (share * 100))


if __name__ == "__main__" and "--" in sys.argv:
    for k in sys.argv[sys.argv.index("--") + 1:] or list(ENEMIES):
        build(k)
