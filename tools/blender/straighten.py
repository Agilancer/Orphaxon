# Makes a generated model's straight parts straight and its flat parts flat. Tripo's models lean, bow and ripple a little:
# posts are not quite upright, a panel's face is a shallow hill, a long edge wanders. straighten(o) puts that right and
# keeps the piece's own shapes and details:
#
#   1. It finds the faces that are meant to be flat: patches of surface all facing much the same way. (On something
#      round the way it faces changes evenly from one side to the other, so that is not taken for a flat face.)
#   2. Square: the whole piece is bent gently, as one soft body, until the patches that are nearly level or upright are
#      exactly so. This takes out lean, taper, bow and twist.
#   3. Flat: each patch is brought onto one plane. What stands on it (bolts, trim, lettering) rides along, because the
#      space round the patch is moved with it, and patches that all but share a plane are given the same one. Only bows
#      and ripples are taken out: grooves and seams are too narrow to be touched, and keep their edges.
#
# With square=False only step 3 is done, each patch keeping its own tilt: for wreckage, which is bent on purpose but
# whose plates are flat.

import bmesh
import math
import numpy as np

RAD = math.radians


class Shape:
    """A triangle mesh as arrays."""

    def __init__(self, me):
        bm = bmesh.new()
        bm.from_mesh(me)
        if any(len(f.verts) != 3 for f in bm.faces):
            bmesh.ops.triangulate(bm, faces=bm.faces[:])
            bm.to_mesh(me)
        bm.free()
        self.V = np.empty(len(me.vertices) * 3, np.float32)
        me.vertices.foreach_get("co", self.V)
        self.V = self.V.reshape(-1, 3).astype(np.float64)
        self.F = np.empty(len(me.polygons) * 3, np.int32)
        me.polygons.foreach_get("vertices", self.F)
        self.F = self.F.reshape(-1, 3).astype(np.int64)
        e = np.sort(self.F[:, [0, 1, 1, 2, 2, 0]].reshape(-1, 2), 1)
        key = e[:, 0] * len(self.V) + e[:, 1]
        order = np.argsort(key, kind="stable")
        same = key[order[1:]] == key[order[:-1]]
        self.pairs = np.stack([order[:-1][same] // 3, order[1:][same] // 3], 1)      # faces that share an edge
        self.size = float((self.V.max(0) - self.V.min(0)).max())
        self.measure()

    def measure(self):
        a, b, c = (self.V[self.F[:, i]] for i in range(3))
        n = np.cross(b - a, c - a)
        l = np.linalg.norm(n, axis=1)
        self.area = l * 0.5
        self.centre = (a + b + c) / 3
        n = n / np.maximum(l, 1e-20)[:, None]
        self.raw = n
        for _ in range(2):                    # the way the surface faces, its finest grain evened out
            vn = np.zeros_like(self.V)
            for i in range(3):
                for k in range(3):
                    vn[:, k] += np.bincount(self.F[:, i], n[:, k] * self.area, len(self.V))
            vn /= np.maximum(np.linalg.norm(vn, axis=1), 1e-20)[:, None]
            n = vn[self.F].sum(1)
            n /= np.maximum(np.linalg.norm(n, axis=1), 1e-20)[:, None]
        self.n = n

    def patches(self, mask):
        """The connected patches of the faces in `mask`: lists of faces."""
        idx = np.nonzero(mask)[0]
        if not len(idx):
            return []
        at = np.full(len(self.F), -1)
        at[idx] = np.arange(len(idx))
        pr = at[self.pairs]
        pr = pr[(pr >= 0).all(1)]
        lab = np.arange(len(idx))
        while len(pr):
            a, b = lab[pr[:, 0]], lab[pr[:, 1]]
            on = a != b
            if not on.any():
                break
            pr, a, b = pr[on], a[on], b[on]
            lo, hi = np.minimum(a, b), np.maximum(a, b)
            o = np.lexsort((lo, hi))                      # each label takes the least of those it touches
            first = np.concatenate([[True], hi[o][1:] != hi[o][:-1]])
            lab[hi[o][first]] = lo[o][first]
            while True:
                up = lab[lab]
                if (up == lab).all():
                    break
                lab = up
        order = np.argsort(lab, kind="stable")
        l = lab[order]
        order = idx[order]
        cuts = np.nonzero(np.diff(l))[0] + 1
        return [p for p in np.split(order, cuts) if len(p)]


def sphere_directions():
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=4, radius=1.0)
    d = np.array([v.co.normalized()[:] for v in bm.verts])
    bm.free()
    return d


def flats(s, least=0.0005, cone=14.0, free=True):
    """The faces meant to be flat: dicts of their faces (f), the way they look (n), where the plane is (d: n.x = d), the
    area, and for those near an axis that axis (k)."""
    total = s.area.sum()
    out = []
    used = np.zeros(len(s.F), bool)

    def take(direction, k, angle):
        mask = ~used & (s.n @ direction > math.cos(RAD(angle)))
        for p in s.patches(mask):
            ar = s.area[p]
            if ar.sum() < least * total or len(p) < 40:
                continue
            m = (s.n[p] * ar[:, None]).sum(0)
            m /= np.linalg.norm(m)
            near = ar[(s.n[p] @ m) > math.cos(RAD(6.0))].sum() / ar.sum()
            if near < (0.62 if k is not None else 0.72):
                continue                      # round, not flat
            if turning(s, p, m) > 3.5:
                continue
            used[p] = True
            h = s.centre[p] @ m
            o = np.argsort(h)
            d = h[o][np.searchsorted(np.cumsum(ar[o]), ar.sum() / 2)]
            out.append(dict(f=p, n=m, d=float(d), area=float(ar.sum()), k=k))

    for k in range(3):
        for sg in (1.0, -1.0):
            e = np.zeros(3)
            e[k] = sg
            take(e, k, cone)
    if free:
        dirs = sphere_directions()
        seen = used | (np.abs(s.n).max(1) > math.cos(RAD(cone)))
        for _ in range(26):
            rest = np.nonzero(~seen)[0]
            if not len(rest) or s.area[rest].sum() < 0.01 * total:
                break
            w = np.zeros(len(dirs))
            for c in np.array_split(rest, max(1, len(rest) // 100000)):
                w += np.bincount(np.argmax(s.n[c] @ dirs.T, 1), s.area[c], len(dirs))
            soft = np.exp((dirs @ dirs.T - 1) / (1 - math.cos(RAD(5.0)))) @ w
            e = dirs[int(np.argmax(soft))]
            if soft.max() < least * 2 * total:
                break
            take(e, None, 11.0)
            seen |= s.n @ e > math.cos(RAD(11.0))
    return out


# ---- a soft body: a grid of control points, smooth between them (cubic B-splines) -------------------------------------

class Soft:
    def __init__(self, lo, hi, cell):
        self.cells = np.maximum(1, np.round((hi - lo) / cell).astype(int))
        self.lo, self.step = lo, np.maximum(hi - lo, 1e-9) / self.cells
        self.shape = tuple(self.cells + 3)
        self.count = int(np.prod(self.shape))

    def basis(self, x, slope=None):
        """For each point: the control points that bear on it (64) and how much; with `slope`, how the amount changes
        along that axis."""
        t = (x - self.lo) / self.step
        i = np.clip(np.floor(t).astype(int), 0, self.cells - 1)
        u = t - i
        ws = []
        for k in range(3):
            v = u[:, k]
            if slope == k:
                w = np.stack([-(1 - v) ** 2 / 2, (3 * v * v - 4 * v) / 2, (-3 * v * v + 2 * v + 1) / 2, v * v / 2], 1) / self.step[k]
            else:
                w = np.stack([(1 - v) ** 3, 3 * v ** 3 - 6 * v * v + 4, -3 * v ** 3 + 3 * v * v + 3 * v + 1, v ** 3], 1) / 6
            ws.append(w)
        W = (ws[0][:, :, None, None] * ws[1][:, None, :, None] * ws[2][:, None, None, :]).reshape(len(x), 64)
        o = np.arange(4)
        I = ((i[:, 0, None] + o)[:, :, None, None] * self.shape[1] * self.shape[2]
             + (i[:, 1, None] + o)[:, None, :, None] * self.shape[2] + (i[:, 2, None] + o)[:, None, None, :]).reshape(len(x), 64)
        return I, W

    def rough(self, c, order):
        """How unevenly the control points move, fed back (D'D c) for differences of that order."""
        g = c.reshape(self.shape)
        out = np.zeros_like(g)
        for k in range(3):
            if g.shape[k] <= order:
                continue
            d = np.diff(g, order, axis=k)
            for _ in range(order):
                pad = [(0, 0)] * 3
                pad[k] = (1, 1)
                d = -np.diff(np.pad(d, pad), axis=k)
            out += d
        return out.ravel()

    def solve(self, rows, smooth, still, steps=70):
        """Control-point moves (3 x count) fitting rows of (I, W, n, t, w): n . move = t, of weight w."""
        flat = [I.ravel() for I, *_ in rows]

        def A(c):
            out = np.zeros_like(c)
            for (I, W, n, _, w), J in zip(rows, flat):
                v = (np.einsum("kij,ij->ik", c[:, I], W) * n).sum(1) * w
                for k in range(3):
                    out[k] += np.bincount(J, (W * (v * n[:, k])[:, None]).ravel(), self.count)
            for k in range(3):
                out[k] += smooth * self.rough(c[k], 2) + still * self.rough(c[k], 1) + still * 0.02 * c[k]
            return out
        b = np.zeros((3, self.count))
        for I, W, n, t, w in rows:
            for k in range(3):
                b[k] += np.bincount(I.ravel(), (W * (t * w * n[:, k])[:, None]).ravel(), self.count)
        c = np.zeros_like(b)
        r = b.copy()
        p = r.copy()
        rs = (r * r).sum()
        first = rs
        for _ in range(steps):
            if rs <= first * 1e-10 or rs == 0:
                break
            q = A(p)
            a = rs / max((p * q).sum(), 1e-30)
            c += a * p
            r -= a * q
            new = (r * r).sum()
            p = r + (new / rs) * p
            rs = new
        return c

    def solve_small(self, rows, smooth, still):
        """The same, outright, for a grid of a few hundred control points whose rows each pull along one axis."""
        D = np.zeros((self.count, self.count))
        one = np.eye(self.count)
        for i in range(self.count):
            D[i] = smooth * self.rough(one[i], 2) + still * self.rough(one[i], 1)
        D += one * still * 0.02
        out = np.zeros((3, self.count))
        for k in range(3):
            N, b = D.copy(), np.zeros(self.count)
            for I, W, n, t, w in rows:
                on = n[:, k] != 0
                if not on.any():
                    continue
                R = np.zeros((on.sum(), self.count))
                np.put_along_axis(R, I[on], W[on] * n[on, k][:, None], 1)
                N += R.T @ (R * w[on][:, None])
                b += R.T @ (t[on] * w[on])
            out[k] = np.linalg.solve(N, b)
        return out

    def move(self, c, x):
        out = np.empty_like(x)
        for a in range(0, len(x), 60000):
            I, W = self.basis(x[a:a + 60000])
            for k in range(3):
                out[a:a + 60000, k] = (c[k][I] * W).sum(1)
        return out


def sample(s, patches, most, rng):
    """Faces of the patches to fit to, no more than `most`, and for each the patch it is of."""
    f = np.concatenate([p["f"] for p in patches])
    of = np.repeat(np.arange(len(patches)), [len(p["f"]) for p in patches])
    if len(f) > most:
        pick = rng.choice(len(f), most, replace=False)
        f, of = f[pick], of[pick]
    return f, of


def turning(s, p, m):
    """How much of the way a patch faces changes evenly across it, as on a rim or a barrel: root mean square, degrees."""
    u = np.cross(m, [1.0, 0, 0] if abs(m[0]) < 0.8 else [0, 1.0, 0])
    u /= np.linalg.norm(u)
    T = np.stack([u, np.cross(m, u)], 1)
    w = s.area[p] / s.area[p].sum()
    x = (s.centre[p] - (s.centre[p] * w[:, None]).sum(0)) @ T
    n = s.n[p] @ T
    n = n - (n * w[:, None]).sum(0)
    N = (x * w[:, None]).T @ x + np.eye(2) * 1e-12 * s.size ** 2
    fit = x @ np.linalg.solve(N, (x * w[:, None]).T @ n)
    return math.degrees(math.sqrt((w[:, None] * fit * fit).sum()))


def square_up(s, rng, limit):
    """One gentle bend of the whole piece toward square. Returns how far off square its flat faces were (degrees)."""
    fl = [p for p in flats(s, free=False) if abs(p["n"][p["k"]]) > math.cos(RAD(limit))]
    if not fl:
        return None
    off = off_square(fl)
    f, of = sample(s, fl, 12000, rng)
    k = np.array([p["k"] for p in fl])[of]
    n = s.n[f]
    soft = Soft(s.V.min(0), s.V.max(0), s.size / 4)
    total = s.area.sum()
    w = s.area[f] / s.area[f].sum() * sum(p["area"] for p in fl) / total
    rows = []
    # the rest of the piece speaks for staying as it is, so that a few rough patches do not skew the whole of it
    still = rng.choice(len(s.F), min(2500, len(s.F)), replace=False, p=s.area / total)
    for j in range(3):
        I, W = soft.basis(s.centre[still], slope=j)
        for k2 in range(3):
            if k2 != j:
                along = np.zeros((len(still), 3))
                along[:, k2] = 1.0
                rows.append((I, W * s.size, along, np.zeros(len(still)), np.full(len(still), 0.02 / len(still))))
    for j in range(3):
        on = k != j
        if not on.any():
            continue
        I, W = soft.basis(s.centre[f][on], slope=j)
        along = np.zeros((on.sum(), 3))
        along[np.arange(on.sum()), k[on]] = 1.0
        tilt = n[on, j] / n[on, k[on]]
        hold = 1.0 / (1.0 + (tilt / math.tan(RAD(7.0))) ** 2) ** 2      # what is steep was likely meant to be
        rows.append((I, W * s.size, along, tilt * s.size, w[on] * hold))
    c = soft.solve_small(rows, 2e-4, 2e-6)
    s.V += soft.move(c, s.V)
    s.measure()
    return off


def off_square(fl):
    fl = [p for p in fl if p["k"] is not None]
    a = np.array([p["area"] for p in fl])
    t = np.degrees(np.arccos(np.clip([abs(p["n"][p["k"]]) for p in fl], 0, 1)))
    return float(np.sqrt((a * t * t).sum() / a.sum())) if len(fl) else 0.0


def ripple(s, fl):
    """How far the flat faces stray from their planes: root mean square, as a share of the piece's size."""
    a = t = 0.0
    for p in fl:
        h = s.centre[p["f"]] @ p["n"] - p["d"]
        t += (s.area[p["f"]] * h * h).sum()
        a += s.area[p["f"]].sum()
    return math.sqrt(t / a) / s.size if a else 0.0


def settle(s, fl, square, share=0.0025):
    """The plane each patch is to lie on: square to the axis if it is near one, and one plane for those all but level
    with each other."""
    for p in fl:
        p["square"] = square and p["k"] is not None and abs(p["n"][p["k"]]) > math.cos(RAD(8.0))
        if p["square"]:
            e = np.zeros(3)
            e[p["k"]] = math.copysign(1.0, p["n"][p["k"]])
            p["n"] = e
        h = s.centre[p["f"]] @ p["n"]
        o = np.argsort(h)
        p["d"] = float(h[o][np.searchsorted(np.cumsum(s.area[p["f"]][o]), p["area"] / 2)])
    for k in range(3):
        for sg in (1, -1):
            same = sorted([p for p in fl if p["square"] and p["k"] == k and p["n"][k] * sg > 0], key=lambda p: -p["area"])
            kept = []
            for p in same:
                near = [q for q in kept if abs(q["d"] - p["d"]) < share * s.size]
                if near:
                    p["d"] = min(near, key=lambda q: abs(q["d"] - p["d"]))["d"]
                else:
                    kept.append(p)


def flatten(s, rng, square, cell, reach, most):
    """Every flat face brought toward its plane, and the space round it moved with it. Only what is broader than the
    grid's cells is taken out (a bow, a ripple): grooves, seams and edges are narrower and stay as sharp as they were.
    What lies further than `reach` from its plane (a share of the size) is taken for detail, not for a fault."""
    fl = flats(s)
    if not fl:
        return
    settle(s, fl, square)
    f, of = sample(s, fl, most, rng)
    n = np.array([p["n"] for p in fl])[of]
    d = np.array([p["d"] for p in fl])[of]
    t = d - (s.centre[f] * n).sum(1)
    hold = 1.0 / (1.0 + (t / (reach * s.size)) ** 2) ** 2
    soft = Soft(s.V.min(0) - s.size * 0.01, s.V.max(0) + s.size * 0.01, s.size * cell)
    I, W = soft.basis(s.centre[f])
    c = soft.solve([(I, W, n, t, s.area[f] / s.area[f].sum() * hold)], 2e-6, 2e-8, steps=60)
    s.V += soft.move(c, s.V)
    s.measure()


def straighten(o, square=True, say=print):
    me = o.data
    s = Shape(me)
    rng = np.random.default_rng(1)
    start = flats(s)
    was = (off_square([p for p in start if p["k"] is not None]), ripple(s, start))
    if square:
        for limit in (11.0, 10.0, 9.0, 8.0):
            square_up(s, rng, limit)
    flatten(s, rng, square, 0.05, 0.012, 24000)
    flatten(s, rng, square, 0.022, 0.0035, 50000)
    end = flats(s)
    now = (off_square([p for p in end if p["k"] is not None]), ripple(s, end))
    me.vertices.foreach_set("co", s.V.astype(np.float32).ravel())
    me.update()
    share = sum(p["area"] for p in end) / s.area.sum()
    say("%s: %d flat faces, %.0f%% of it; off square %.2f -> %.2f degrees; ripple %.2f -> %.2f thousandths"
        % (o.name, len(end), share * 100, was[0], now[0], was[1] * 1000, now[1] * 1000))
    return dict(flat=len(end), share=round(share, 3), off_square=[round(was[0], 2), round(now[0], 2)],
                ripple=[round(was[1] * 1000, 2), round(now[1] * 1000, 2)])
