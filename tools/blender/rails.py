# What straighten.py leaves crooked. It goes by flat faces, and long thin things have none to speak of: the uprights and
# rungs of a ladder, the sides of a catwalk, a barrel. Here the piece is measured slice by slice along its length, and each
# slice is slid (and drawn out or in across) so that its sides come to lie on two straight lines. Also boxes drawn in
# perspective, with a sloping top or sides that close in, things that stand side by side on no common floor, and feet and
# wheels that do not stand level or opposite each other.
# kit.py calls true() for the pieces that have `rails` in kit_pieces.py.

import numpy as np


def faces(V, F):
    a, b, c = V[F[:, 0]], V[F[:, 1]], V[F[:, 2]]
    n = np.cross(b - a, c - a)
    area = np.linalg.norm(n, axis=1)
    return (a + b + c) / 3, n / np.maximum(area, 1e-12)[:, None], area / 2


def quantile(x, w, q):
    o = np.argsort(x)
    s = np.cumsum(w[o])
    return float(x[o][min(np.searchsorted(s, q * s[-1]), len(o) - 1)])


def course(t, x, w, at, wide, q=0.5):
    """The middle (or another quantile) of x along t, read at the places `at` through a window `wide`, and smoothed."""
    got = np.full(len(at), np.nan)
    for i, a in enumerate(at):
        m = np.abs(t - a) < wide / 2
        if w[m].sum() > 0:
            got[i] = quantile(x[m], w[m], q)
    ok = ~np.isnan(got)
    got = np.interp(at, at[ok], got[ok])
    K = np.exp(-0.5 * ((at[:, None] - at[None]) / (wide * 0.45)) ** 2)
    return (K @ got) / K.sum(1)


def across(x, L, R, TL, TR):
    """x carried from between L and R to between TL and TR; what lies outside them is only slid, so it keeps its thickness."""
    s = np.clip((x - L) / (R - L), 0, 1)
    return x + (1 - s) * (TL - L) + s * (TR - R)


def sides(V, F, long, wide, share, window):
    """Where the two long sides run: the faces that look outward in the outer part of the piece."""
    c, n, a = faces(V, F)
    lo, hi = V[:, long].min(), V[:, long].max()
    at = np.linspace(lo, hi, 41)
    e0, e1 = quantile(c[:, wide], a, 0.01), quantile(c[:, wide], a, 0.99)
    mid, half = (e0 + e1) / 2, (e1 - e0) / 2
    out = []
    for sg in (-1, 1):
        m = ((c[:, wide] - mid) * sg > share * half) & (n[:, wide] * sg > 0.6)
        out.append(course(c[m, long], c[m, wide], a[m], at, window * (hi - lo)))
    return at, out[0], out[1]


def deck(V, F, level=True):
    """A walkway lying along x: its sides made parallel, its tread level and at the height of 0."""
    at, L, R = sides(V, F, 0, 1, 0.45, 0.16)
    half = (np.median(R) - np.median(L)) / 2
    was = max(np.ptp(L), np.ptp(R))
    x = V[:, 0]
    V[:, 1] = across(V[:, 1], np.interp(x, at, L), np.interp(x, at, R), -half, half)
    c, n, a = faces(V, F)
    up = (n[:, 2] > 0.8) & (np.abs(c[:, 1]) < half * 0.85)
    sunk = V[:, 2].max() - 0.4 * np.ptp(V[:, 2])
    up &= c[:, 2] > sunk
    T = course(c[up, 0], c[up, 2], a[up], at, 0.2 * (at[-1] - at[0]), 0.6)
    V[:, 2] -= np.interp(x, at, T) if level else np.median(T)
    return "its sides strayed by %.0f mm, its tread by %.0f mm" % (was * 1000, np.ptp(T) * 1000)


def ladder(V, F):
    """Its uprights made straight and parallel, its rungs level."""
    lo, hi = V[:, 2].min(), V[:, 2].max()
    at, L, R = sides(V, F, 2, 0, 0.5, 0.12)
    half = (np.median(R) - np.median(L)) / 2
    was = max(np.ptp(L), np.ptp(R))
    z = V[:, 2].copy()
    V[:, 0] = across(V[:, 0], np.interp(z, at, L), np.interp(z, at, R), -half, half)
    c, n, a = faces(V, F)
    runs = []
    for sg in (-1, 1):                                    # how far each upright wanders to and fro
        m = c[:, 0] * sg > half * 0.75
        front = course(c[m & (n[:, 1] < -0.5), 2], c[m & (n[:, 1] < -0.5), 1], a[m & (n[:, 1] < -0.5)], at, 0.12 * (hi - lo))
        back = course(c[m & (n[:, 1] > 0.5), 2], c[m & (n[:, 1] > 0.5), 1], a[m & (n[:, 1] > 0.5)], at, 0.12 * (hi - lo))
        runs.append((front + back) / 2)
    V[:, 1] = across_y(V, z, at, runs, half)
    c, n, a = faces(V, F)
    m = np.abs(c[:, 0]) < half * 0.7                      # the rungs: where there is something between the uprights
    bins = np.linspace(lo, hi, 241)
    h = np.histogram(c[m, 2], bins, weights=a[m])[0]
    h = np.convolve(h, np.ones(9) / 9, "same")
    tops = [i for i in range(1, 239) if h[i] >= h[i - 1] and h[i] > h[i + 1] and h[i] > 0.35 * h.max()]
    heights, tilts = [], []
    for i in tops:
        z0 = (bins[i] + bins[i + 1]) / 2
        g = m & (np.abs(c[:, 2] - z0) < 0.03 * (hi - lo))
        k = np.polyfit(c[g, 0], c[g, 2], 1, w=np.sqrt(a[g]))
        heights.append(float(np.polyval(k, 0.0)))
        tilts.append(float(k[0]))
    V[:, 2] -= np.interp(V[:, 2], heights, tilts) * np.clip(V[:, 0], -half, half)
    return ("its uprights strayed by %.0f mm across and %.0f mm to and fro; %d rungs, sloping by up to %.1f degrees"
            % (was * 1000, max(np.ptp(r) for r in runs) * 1000, len(tops), np.degrees(np.arctan(np.abs(tilts).max()))))


def across_y(V, z, at, runs, half):
    s = np.clip((V[:, 0] + half) / (2 * half), 0, 1)
    return V[:, 1] - (1 - s) * np.interp(z, at, runs[0]) - s * np.interp(z, at, runs[1])


def rod(V, F, axis, start, end):
    """A barrel or a pole that lies along an axis ("x", "y" or "z") between two shares of the piece's length: its middle is
    brought onto one line parallel to it, and what holds it follows within a short stretch."""
    k = "xyz".index(axis)
    lo, hi = V[:, k].min(), V[:, k].max()
    a, b = lo + start * (hi - lo), lo + end * (hi - lo)
    c, n, area = faces(V, F)
    at = np.linspace(a, b, 25)
    most = 0.0
    for j in range(3):
        if j == k:
            continue
        m = (c[:, k] >= a) & (c[:, k] <= b)
        low, high = (course(c[m & (n[:, j] * s > 0.5), k], c[m & (n[:, j] * s > 0.5), j], area[m & (n[:, j] * s > 0.5)], at, 0.3 * (b - a))
                     for s in (-1, 1))
        mid = (low + high) / 2
        line = 0.0 if abs(np.median(mid)) < 0.05 * (hi - lo) else np.median(mid)
        fade = np.clip(1 - np.maximum(a - V[:, k], V[:, k] - b) / (0.12 * (hi - lo)), 0, 1)
        V[:, j] -= (np.interp(V[:, k], at, mid) - line) * fade * fade * (3 - 2 * fade)
        most = max(most, np.ptp(mid))
    return "its rod strayed by %.0f mm" % (most * 1000)


def barrel(V, F, axis, start, end):
    """The thickness of a barrel between two shares of the piece's length made the same all along."""
    k = "xyz".index(axis)
    i, j = [q for q in range(3) if q != k]
    lo, hi = V[:, k].min(), V[:, k].max()
    a, b = lo + start * (hi - lo), lo + end * (hi - lo)
    c, n, area = faces(V, F)
    m = (c[:, k] >= a) & (c[:, k] <= b) & (np.abs(n[:, k]) < 0.5)
    at = np.linspace(a, b, 25)
    r = course(c[m, k], np.hypot(c[m, i], c[m, j]), area[m], at, 0.12 * (b - a))
    edge = np.clip(np.minimum(V[:, k] - a, b - V[:, k]) / (0.06 * (b - a)), 0, 1)
    f = 1 + (np.median(r) / np.interp(V[:, k], at, r) - 1) * edge * edge * (3 - 2 * edge)
    V[:, i] *= f
    V[:, j] *= f
    return "its barrel was %.0f to %.0f mm thick" % (r.min() * 2000, r.max() * 2000)


def under(V, F):
    """The underside of a long body on legs (a conveyor) made level: the body between it and its top, and the legs below it,
    are each stretched or pressed to fit. The piece stands on 0 already."""
    c, n, a = faces(V, F)
    top = quantile(c[n[:, 2] > 0.8, 2], a[n[:, 2] > 0.8], 0.6)
    lo, hi = V[:, 0].min(), V[:, 0].max()
    m = (n[:, 2] < -0.6) & (c[:, 2] > 0.3 * top) & (np.abs(c[:, 0] - (lo + hi) / 2) < 0.47 * (hi - lo))
    at = np.linspace(lo, hi, 41)
    B = course(c[m, 0], c[m, 2], a[m], at, 0.1 * (hi - lo), 0.2)
    b, to, z = np.interp(V[:, 0], at, B), np.median(B), V[:, 2]
    V[:, 2] = np.where(z < b, z * to / b, np.where(z < top, to + (z - b) * (top - to) / (top - b), z))
    return "its underside strayed by %.0f mm" % (np.ptp(B) * 1000)


def block(V, F, start, end):
    """Boxes between two shares of the piece's height that get narrower toward the back: their sides made parallel."""
    lo, H = V[:, 2].min(), np.ptp(V[:, 2])
    a, b = lo + start * H, lo + end * H
    c, n, area = faces(V, F)
    g = (c[:, 2] > a) & (c[:, 2] < b)
    at = np.linspace(quantile(c[g, 1], area[g], 0.02), quantile(c[g, 1], area[g], 0.98), 25)
    mid = quantile(c[g, 0], area[g], 0.5)
    L, R = (course(c[m, 1], c[m, 0], area[m], at, 0.25 * (at[-1] - at[0]))
            for m in (g & (n[:, 0] < -0.6) & (c[:, 0] < mid), g & (n[:, 0] > 0.6) & (c[:, 0] > mid)))
    was = R - L
    X = across(V[:, 0], np.interp(V[:, 1], at, L), np.interp(V[:, 1], at, R), np.quantile(L, 0.15), np.quantile(R, 0.85))
    w = np.clip((V[:, 2] - a) / (0.01 * H) + 0.5, 0, 1) * np.clip((b - V[:, 2]) / (0.01 * H) + 0.5, 0, 1)
    V[:, 0] += (X - V[:, 0]) * w
    return "its boxes were %.0f to %.0f mm wide" % (was.min() * 1000, was.max() * 1000)


def plane(x, y, z, w, reach):
    """The plane most of these points lie on, as (a, b, c): z = ax + by + c. What is further off than `reach` counts little."""
    A = np.c_[x, y, np.ones(len(x))]
    v = w
    for _ in range(15):
        k = np.linalg.lstsq((A * v[:, None]).T @ A, (A * v[:, None]).T @ z, rcond=None)[0]
        v = w / (1 + ((A @ k - z) / reach) ** 2)
    return k


def roof(V, F):
    """A box whose top slopes, as if drawn in perspective: every column of it is drawn out until the top is level."""
    c, n, a = faces(V, F)
    low, H = V[:, 2].min(), np.ptp(V[:, 2])
    g = (n[:, 2] > 0.93) & (c[:, 2] > low + 0.75 * H)
    k = plane(c[g, 0], c[g, 1], c[g, 2], a[g], 0.01 * H)
    r = np.c_[np.clip(V[:, 0], *np.quantile(c[g, 0], (0.01, 0.99))), np.clip(V[:, 1], *np.quantile(c[g, 1], (0.01, 0.99))), np.ones(len(V))] @ k
    V[:, 2] = low + (V[:, 2] - low) * (r.max() - low) / (r - low)
    return "its top sloped by %.1f degrees" % np.degrees(np.arctan(np.hypot(k[0], k[1])))


def bodies(V, F):
    """Things that stand side by side but not on one floor (a desk and its chair): each is set down, its feet level."""
    p = np.arange(len(V))
    while True:
        q = p.copy()
        m = p[F].min(1)
        for i in range(3):
            np.minimum.at(q, F[:, i], m)
        q = q[q]
        if (q == p).all():
            break
        p = q
    ids, n = np.unique(p, return_counts=True)
    big = ids[n > 0.03 * len(V)]
    mids = np.array([(V[p == i].min(0) + V[p == i].max(0)) / 2 for i in big])
    for i in ids[n <= 0.03 * len(V)]:                     # crumbs go with the body nearest to them
        p[p == i] = big[np.argmin(((mids - V[p == i].mean(0)) ** 2).sum(1))]
    told = []
    for i in big:
        on = np.where(p == i)[0]
        B = V[on]
        lo, size = B.min(0), np.ptp(B, axis=0)
        cell = np.minimum(((B[:, :2] - lo[:2]) / size[:2] * 12).astype(int), 11) @ np.array([12, 1])
        under = np.full(144, np.inf)
        np.minimum.at(under, cell, B[:, 2])
        foot = np.where(under < lo[2] + 0.10 * size[2])[0]
        at = lo[:2] + (np.stack([foot // 12, foot % 12], 1) + 0.5) / 12 * size[:2]
        k = plane(at[:, 0], at[:, 1], under[foot], np.ones(len(foot)), 0.01 * size[2])
        f = np.c_[B[:, :2], np.ones(len(B))] @ k
        mean = float(np.median(under[foot]))
        V[on, 2] -= mean + (f - mean) * np.clip(1 - (B[:, 2] - f) / (0.4 * size[2]), 0, 1)
        V[on, 2] -= V[on, 2].min()
        told.append("%.0f mm (%.1f degrees)" % (mean * 1000, np.degrees(np.arctan(np.hypot(k[0], k[1])))))
    return "its %d bodies stood off the ground by %s" % (len(big), ", ".join(told))


def stands(V):
    """Where it touches the ground in each quarter of its plan, and the plane through them (a, b, c)."""
    lo, hi = V[:, :2].min(0), V[:, :2].max(0)
    foot = V[V[:, 2] < V[:, 2].min() + 0.12 * np.ptp(V[:, 2])]
    mid = (foot[:, :2].min(0) + foot[:, :2].max(0)) / 2
    low = []
    for i in (-1, 1):
        for j in (-1, 1):
            q = foot[((foot[:, 0] - mid[0]) * i > 0.1 * (hi[0] - lo[0])) & ((foot[:, 1] - mid[1]) * j > 0.1 * (hi[1] - lo[1]))]
            if len(q) > 9:                                # not its very lowest point, which may be a crumb
                z = np.quantile(q[:, 2], (0.03, 0.12))
                low.append([*q[q[:, 2] <= z[1], :2].mean(0), z[0]])
    if len(low) < 4:
        return None, None
    low = np.array(low)
    return low, np.linalg.lstsq(np.c_[low[:, :2], np.ones(4)], low[:, 2], rcond=None)[0]


def feet(V, F, whole):
    """What stands on four wheels or feet, one lower than another: turned as a whole until they are level, or only its
    lower part moved, where the rest stands straight already."""
    low, k = stands(V)
    if k is None:
        return "it stands on less than four feet"
    if whole:
        n = np.array([-k[0], -k[1], 1.0])
        n /= np.linalg.norm(n)
        v = np.cross(n, [0, 0, 1.0])
        K = np.array([[0, -v[2], v[1]], [v[2], 0, -v[0]], [-v[1], v[0], 0]])
        V[:] = V @ (np.eye(3) + K + K @ K / (1 + n[2])).T
    else:
        f = np.c_[V[:, :2], np.ones(len(V))] @ k
        V[:, 2] -= (f - low[:, 2].mean()) * np.clip(1 - (V[:, 2] - f) / (0.4 * np.ptp(V[:, 2])), 0, 1)
    V[:, 2] -= V[:, 2].min()
    return "its feet stood %.0f mm uneven" % (np.ptp(low[:, 2]) * 1000)


def standing(V, side):
    """Where the wheels on one side (-1 near, 1 far) touch the ground along x."""
    low = V[(V[:, 2] < 0.05 * np.ptp(V[:, 2])) & (V[:, 1] * side > 0.1 * np.ptp(V[:, 1]))]
    x = np.sort(low[:, 0])
    runs = np.split(x, np.where(np.diff(x) > 0.06 * np.ptp(V[:, 0]))[0] + 1)
    return np.array([(r[0] + r[-1]) / 2 for r in runs if len(r) and np.ptp(r) > 0.04 * np.ptp(V[:, 0])])


def axles(V, F):
    """A vehicle whose far wheels are not opposite its near ones: the lower part of its far side slid along until they are.
    A wheel and its arch move as they are; what lies between them is stretched or pressed."""
    near, far = standing(V, -1), standing(V, 1)
    if len(near) != len(far) or not len(near):
        return "its wheels can't be told apart (%d near, %d far)" % (len(near), len(far))
    L, H, W = np.ptp(V[:, 0]), np.ptp(V[:, 2]), np.ptp(V[:, 1])
    d, r = near - far, 0.1 * L
    at = np.concatenate([[V[:, 0].min()], *[(f - r, f + r) for f in far], [V[:, 0].max()]])
    by = np.concatenate([[0], np.repeat(d, 2), [0]])
    ease = lambda t: np.clip(t, 0, 1) ** 2 * (3 - 2 * np.clip(t, 0, 1))
    V[:, 0] += np.interp(V[:, 0], at, by) * ease(V[:, 1] / (0.2 * W) + 0.5) * ease((0.75 * H - V[:, 2]) / (0.25 * H))
    return "its far wheels stood %s mm out of line" % ", ".join("%+.0f" % (q * 1000) for q in d)


def tuck(V, F, x0, x1, y0, y1, z):
    """What hangs below z in this part of its plan (a wheel too many) pushed up flat into what is above it. All in shares of
    the piece's length, depth and height."""
    (X, Y, Z), (w, d, h) = V.min(0), np.ptp(V, axis=0)
    x0, x1, y0, y1, z = X + x0 * w, X + x1 * w, Y + y0 * d, Y + y1 * d, Z + z * h
    m = (V[:, 0] > x0) & (V[:, 0] < x1) & (V[:, 1] > y0) & (V[:, 1] < y1) & (V[:, 2] < z)
    V[m, 2] = z + 0.02 * (V[m, 2] - z)
    return "%d points tucked away" % m.sum()


def true(V, F, kind):
    """V is changed in place; tells what was amiss."""
    if isinstance(kind, tuple):
        return {"rod": rod, "barrel": barrel, "block": block, "tuck": tuck}[kind[0]](V, F, *kind[1:])
    return {"deck": deck, "ladder": ladder, "roof": roof, "bodies": bodies, "under": under, "axles": axles,
            "feet": lambda V, F: feet(V, F, False), "wheels": lambda V, F: feet(V, F, True)}[kind](V, F)
