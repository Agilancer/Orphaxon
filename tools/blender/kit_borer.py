# Gives the great worm its bones: Tripo made it straight, without any. Called by kit_enemies.py.
# Its mouth is brought toward -Y and its middle line onto the y axis; a chain of bones runs from its tail to its mouth, as
# the burrower's does. It has no moves of its own: the game bends it (scripts/borer.gd).

import bpy
import math
import numpy as np
from mathutils import Matrix, Vector

import kit_burrower


FACES = 90000


def make(mesh):
    if len(mesh.data.polygons) > FACES:
        m = mesh.modifiers.new("fewer", "DECIMATE")
        m.ratio = FACES / len(mesh.data.polygons)
        with bpy.context.temp_override(object=mesh, active_object=mesh, selected_objects=[mesh]):
            bpy.ops.object.modifier_apply(modifier=m.name)
    n = len(mesh.data.vertices)
    co = np.empty(n * 3, np.float32)
    mesh.data.vertices.foreach_get("co", co)
    m = np.array(mesh.matrix_world)
    co = co.reshape(-1, 3).astype(np.float64) @ m[:3, :3].T + m[:3, 3]
    # its long axis (from the spread of its points), laid along y
    mid = (co.min(0) + co.max(0)) / 2
    q = co - mid
    _, vec = np.linalg.eigh(q.T @ q)
    long = vec[:, 2]
    side = np.cross(long, (0, 0, 1.0))
    side /= np.linalg.norm(side)
    up = np.cross(side, long)
    s = q @ long
    wide = lambda part: float(np.percentile(np.abs(q[part] @ side), 95))      # noqa: E731
    if wide(s > np.percentile(s, 90)) > wide(s < np.percentile(s, 10)):
        long, side = -long, -side                         # the mouth is the wide end, and goes to -Y
    p = np.stack([q @ side, q @ long, q @ up], 1)
    lo, hi = p[:, 1].min(), p[:, 1].max()
    # what bend is left in its middle line is taken out
    at = np.linspace(lo, hi, 25)
    cx, cz = [], []
    for y in at:
        near = p[np.abs(p[:, 1] - y) < (hi - lo) * 0.03]
        cx.append((np.percentile(near[:, 0], 3) + np.percentile(near[:, 0], 97)) / 2)
        cz.append((np.percentile(near[:, 2], 3) + np.percentile(near[:, 2], 97)) / 2)
    ease = np.ones(5) / 5
    cx, cz = (np.convolve(np.pad(c, 2, mode="edge"), ease, "valid") for c in (cx, cz))
    p[:, 0] -= np.interp(p[:, 1], at, cx)
    p[:, 2] -= np.interp(p[:, 1], at, cz)
    if np.linalg.det(np.stack([side, long, up])) < 0:
        p[:, 0] = -p[:, 0]
    mesh.matrix_world = Matrix.Identity(4)
    mesh.data.vertices.foreach_set("co", p.astype(np.float32).ravel())
    mesh.data.update()
    if mesh.data.has_custom_normals:
        with bpy.context.temp_override(object=mesh, active_object=mesh, selected_objects=[mesh]):
            bpy.ops.mesh.customdata_custom_splitnormals_clear()
    mesh.data.shade_smooth()
    arm = kit_burrower.bones(mesh)
    for b in arm.pose.bones:
        b.matrix_basis.identity()
    print("KIT borer: %.2f long, %.2f thick at the mouth" % (hi - lo, 2 * np.percentile(np.abs(p[p[:, 1] < lo + 0.1 * (hi - lo), 2]), 98)))
    return arm
