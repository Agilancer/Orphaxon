// Solid forms with depth, brought down to the pixel grid as hard clusters.
//
// A figure is built of forms in three dimensions (x ahead, y down, z to the eye). They are sampled S x S to a pixel into
// one depth buffer, and each pixel takes the ONE ramp colour most of its samples landed on. Colours are never mixed, so
// there is no anti-aliasing anywhere, and what hides what is settled by depth, never by the order of drawing.
import { Img, clamp, lerp } from './px.mjs';
import { INK, LIGHT, shift, rampOf } from './pal.mjs';
export const S = 4;
export const add = (a, b, k = 1) => [a[0] + b[0] * k, a[1] + b[1] * k, a[2] + b[2] * k];
export const sub = (a, b) => [a[0] - b[0], a[1] - b[1], a[2] - b[2]];
export const mul = (a, k) => [a[0] * k, a[1] * k, a[2] * k];
export const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
export const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
export const len = (a) => Math.hypot(a[0], a[1], a[2]);
export const norm = (a) => { const l = len(a) || 1; return [a[0] / l, a[1] / l, a[2] / l]; };
export const mix = (a, b, t) => [lerp(a[0], b[0], t), lerp(a[1], b[1], t), lerp(a[2], b[2], t)];
const rad = Math.PI / 180;
// a frame: origin o, X ahead, Y down, Z to the eye (its own). turned: yaw about Y, then pitch about Z (+ = nose down)
export const frame = (o, X = [1, 0, 0], Y = [0, 1, 0], Z = [0, 0, 1]) => ({ o, X, Y, Z, at: (x, y, z = 0) => [o[0] + X[0] * x + Y[0] * y + Z[0] * z, o[1] + X[1] * x + Y[1] * y + Z[1] * z, o[2] + X[2] * x + Y[2] * y + Z[2] * z], dir: (x, y, z = 0) => [X[0] * x + Y[0] * y + Z[0] * z, X[1] * x + Y[1] * y + Z[1] * z, X[2] * x + Y[2] * y + Z[2] * z] });
export const turn = (f, { yaw = 0, pitch = 0, roll = 0 }, o = null) => { let { X, Y, Z } = f; const rot = (A, B, a) => { const c = Math.cos(a * rad), s = Math.sin(a * rad); return [add(mul(A, c), B, s), add(mul(B, c), A, -s)]; }; if (yaw) [X, Z] = rot(X, Z, yaw); if (pitch) [X, Y] = rot(X, Y, pitch); if (roll) [Y, Z] = rot(Y, Z, roll); return frame(o || f.o, X, Y, Z); };
// the frame of a bone from a to b: Y runs along it, Z turned as near to `ref` as it can be
export const bone = (a, b, ref = [0, 0, 1]) => { const Y = norm(sub(b, a)); let Z = sub(ref, mul(Y, dot(ref, Y))); if (len(Z) < 1e-3) Z = Math.abs(Y[0]) < 0.9 ? cross(Y, [1, 0, 0]) : cross(Y, [0, 1, 0]); Z = norm(Z); const f = frame(a, cross(Y, Z), Y, Z); f.len = len(sub(b, a)); return f; };
// two bones to a target, the joint pushed toward `pole`
export const ik = (a, t, l1, l2, pole) => { let d = sub(t, a), L = len(d); const M = l1 + l2 - 0.05, m = Math.abs(l1 - l2) + 0.05; if (L > M) { t = add(a, d, M / L); d = sub(t, a); L = M; } else if (L < m) { d = L < 0.01 ? [0, 1, 0] : d; t = add(a, norm(d), m); d = sub(t, a); L = m; } const u = norm(d), c = (l1 * l1 + L * L - l2 * l2) / (2 * L), h = Math.sqrt(Math.max(0, l1 * l1 - c * c)); let p = sub(pole, mul(u, dot(pole, u))); p = len(p) < 1e-3 ? [u[1], -u[0], 0] : norm(p); return { mid: add(add(a, u, c), p, h), end: t }; };

// a stuff: a ramp, the cuts of light between its steps, how it shines. fn(q, i) may answer another step or a colour.
export const stuff = (R, o = {}) => ({ R, cuts: o.cuts || [-0.25, 0.12, 0.45, 0.74, 0.93], lo: o.lo ?? 0, hi: o.hi ?? R.length - 1, spec: o.spec ?? 0, rim: o.rim ?? 0, fn: o.fn || null, glow: o.glow || 0 });
const HALF = (() => { const v = [LIGHT[0], LIGHT[1], LIGHT[2] + 1], l = Math.hypot(...v); return v.map((a) => a / l); })();
export class Vol {
  constructor(w, h, ox, oy) { this.w = w; this.h = h; this.ox = ox; this.oy = oy; this.W = w * S; this.H = h * S; const n = this.W * this.H; this.z = new Float32Array(n).fill(-1e9); this.c = new Uint32Array(n); this.g = new Uint8Array(n); this.k = 1; this.dim = 0; this.sk = null; }
  tone(M, q) { const n = q.n, l = n[0] * LIGHT[0] + n[1] * LIGHT[1] + n[2] * LIGHT[2]; let i = M.lo; if (M.glow) i = M.hi - (n[2] > 0.75 ? 0 : n[2] > 0.45 ? 1 : 2) * M.glow; else { for (const c of M.cuts) if (l > c) i++; i = Math.min(i, M.hi - (M.spec ? 1 : 0)); if (M.spec && n[0] * HALF[0] + n[1] * HALF[1] + n[2] * HALF[2] > M.spec) i = M.hi; if (M.rim && n[2] < 0.42 && n[1] < -0.25) i = Math.max(i, M.hi - 2); i -= this.dim; } q.l = l; if (M.fn) { const r = M.fn(q, i); if (r === null) return 0; if (typeof r === 'number') { if (r > 255) return r; i = r; } } return M.R[clamp(Math.round(i), 0, M.R.length - 1)]; }
  _box(P, r) { let a = 1e9, b = 1e9, c = -1e9, d = -1e9; P.forEach((p, i) => { const R = Array.isArray(r) ? r[i] : r; a = Math.min(a, p[0] - R); b = Math.min(b, p[1] - R); c = Math.max(c, p[0] + R); d = Math.max(d, p[1] + R); }); return [Math.max(0, Math.floor((a + this.ox) * S)), Math.max(0, Math.floor((b + this.oy) * S)), Math.min(this.W - 1, Math.ceil((c + this.ox) * S)), Math.min(this.H - 1, Math.ceil((d + this.oy) * S))]; }
  // a rounded cone, or a chain of them: pts, a radius at each. q.u 0..1 along the whole, q.s -1..1 across
  tube(pts, rs, M, g) { const T = [0]; for (let i = 1; i < pts.length; i++) T.push(T[i - 1] + len(sub(pts[i], pts[i - 1]))); const all = T[T.length - 1] || 1; for (let i = 0; i + 1 < pts.length; i++) this._cone(pts[i], pts[i + 1], rs[i], rs[i + 1], M, g, T[i] / all, T[i + 1] / all); }
  _cone(a, b, ra, rb, M, g, u0, u1) {
    const [x0, y0, x1, y1] = this._box([a, b], [ra, rb]), dx = b[0] - a[0], dy = b[1] - a[1], dz = b[2] - a[2], l2 = dx * dx + dy * dy, L = Math.sqrt(l2) || 1, q = { n: [0, 0, 1] };
    for (let Y = y0; Y <= y1; Y++) for (let X = x0; X <= x1; X++) { const px = (X + 0.5) / S - this.ox, py = (Y + 0.5) / S - this.oy; let bz = -1e9, bt = 0, br = 1, ex = 0, ey = 0;
      const t0 = l2 > 0.01 ? clamp(((px - a[0]) * dx + (py - a[1]) * dy) / l2) : 0; for (const t of l2 > 0.01 && Math.abs(dz) < L * 1.5 ? [t0] : [t0, 0, 1]) { const r = lerp(ra, rb, t), qx = px - a[0] - dx * t, qy = py - a[1] - dy * t, d2 = qx * qx + qy * qy; if (d2 > r * r) continue; const z = a[2] + dz * t + Math.sqrt(r * r - d2); if (z > bz) { bz = z; bt = t; br = r; ex = qx; ey = qy; } }
      if (bz < -1e8) continue; const i = Y * this.W + X; if (bz <= this.z[i]) continue; q.n[0] = ex / br; q.n[1] = ey / br; q.n[2] = Math.sqrt(Math.max(0, 1 - q.n[0] ** 2 - q.n[1] ** 2)); q.u = lerp(u0, u1, bt); q.s = (ex * -dy + ey * dx) / L / br; q.x = px; q.y = py; const c = this.tone(M, q); if (c) { this.z[i] = bz; this.c[i] = c; this.g[i] = g; } }
  }
  // an ellipsoid in a frame, radii along its axes. q.p: the point in the unit ball. clip(p) false: a hole
  ball(F, c, r, M, g, clip) {
    const o = F.at(...c), A = mul(F.X, r[0]), B = mul(F.Y, r[1]), D = mul(F.Z, r[2]), R = [Math.hypot(A[0], B[0], D[0]), Math.hypot(A[1], B[1], D[1])], i0 = mul(F.X, 1 / r[0]), i1 = mul(F.Y, 1 / r[1]), i2 = mul(F.Z, 1 / r[2]), a = i0[2] ** 2 + i1[2] ** 2 + i2[2] ** 2, q = { n: null, p: null };
    const x0 = Math.max(0, Math.floor((o[0] - R[0] + this.ox) * S)), x1 = Math.min(this.W - 1, Math.ceil((o[0] + R[0] + this.ox) * S)), y0 = Math.max(0, Math.floor((o[1] - R[1] + this.oy) * S)), y1 = Math.min(this.H - 1, Math.ceil((o[1] + R[1] + this.oy) * S));
    for (let Y = y0; Y <= y1; Y++) for (let X = x0; X <= x1; X++) { const px = (X + 0.5) / S - this.ox, py = (Y + 0.5) / S - this.oy, dx = px - o[0], dy = py - o[1], u = i0[0] * dx + i0[1] * dy, v = i1[0] * dx + i1[1] * dy, w = i2[0] * dx + i2[1] * dy, b = u * i0[2] + v * i1[2] + w * i2[2], e = u * u + v * v + w * w - 1, k = b * b - a * e; if (k < 0) continue; const sq = Math.sqrt(k);
      for (const z of clip ? [(-b + sq) / a, (-b - sq) / a] : [(-b + sq) / a]) { const i = Y * this.W + X; if (o[2] + z <= this.z[i]) break; const p = [u + i0[2] * z, v + i1[2] * z, w + i2[2] * z]; if (clip && !clip(p)) continue; let n = norm(add(add(mul(i0, p[0]), i1, p[1]), i2, p[2])); q.back = n[2] < 0; if (q.back) n = mul(n, -1); q.n = n; q.p = p; q.x = px; q.y = py; const c = this.tone(M, q); if (c) { this.z[i] = o[2] + z; this.c[i] = c; this.g[i] = g; } break; } }
  }
  // a skin over rings of points; q.i, q.j run over the grid (0..1 both). loft(): rings in a frame
  mesh(V, M, g, o = {}) {
    const n = V.length, m = V[0].length, N = V.map((r, i) => r.map((_, j) => { const A = V[Math.max(0, i - 1)][j], B = V[Math.min(n - 1, i + 1)][j], wrap = o.wrap, C = V[i][wrap ? (j - 1 + m - 1) % (m - 1) : Math.max(0, j - 1)], D = V[i][wrap ? (j + 1) % (m - 1) : Math.min(m - 1, j + 1)]; return norm(cross(sub(B, A), sub(D, C))); })), q = { n: null };
    const flat = o.flat, tri = (a, b, c, na, nb, nc, ia, ib, ic) => { const A = (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0]); if (Math.abs(A) < 1e-5) return; const [x0, y0, x1, y1] = this._box([a, b, c], 0), fn = flat ? norm(cross(sub(b, a), sub(c, a))) : null;
      for (let Y = y0; Y <= y1; Y++) for (let X = x0; X <= x1; X++) { const px = (X + 0.5) / S - this.ox, py = (Y + 0.5) / S - this.oy, w1 = ((px - a[0]) * (c[1] - a[1]) - (py - a[1]) * (c[0] - a[0])) / A, w2 = ((b[0] - a[0]) * (py - a[1]) - (b[1] - a[1]) * (px - a[0])) / A, w0 = 1 - w1 - w2; if (w0 < -1e-3 || w1 < -1e-3 || w2 < -1e-3) continue; const z = a[2] * w0 + b[2] * w1 + c[2] * w2, i = Y * this.W + X; if (z <= this.z[i]) continue;
        let nn = fn || norm([na[0] * w0 + nb[0] * w1 + nc[0] * w2, na[1] * w0 + nb[1] * w1 + nc[1] * w2, na[2] * w0 + nb[2] * w1 + nc[2] * w2]); if (nn[2] < 0) nn = mul(nn, -1); q.n = nn; q.i = ia[0] * w0 + ib[0] * w1 + ic[0] * w2; q.j = ia[1] * w0 + ib[1] * w1 + ic[1] * w2; q.x = px; q.y = py; const col = this.tone(M, q); if (col) { this.z[i] = z; this.c[i] = col; this.g[i] = g; } } };
    for (let i = 0; i + 1 < n; i++) for (let j = 0; j + 1 < m; j++) { const I = (a, b) => [a / (n - 1), b / (m - 1)]; tri(V[i][j], V[i][j + 1], V[i + 1][j], N[i][j], N[i][j + 1], N[i + 1][j], I(i, j), I(i, j + 1), I(i + 1, j)); tri(V[i + 1][j], V[i][j + 1], V[i + 1][j + 1], N[i + 1][j], N[i][j + 1], N[i + 1][j + 1], I(i + 1, j), I(i, j + 1), I(i + 1, j + 1)); }
  }
  // rings along a frame's Y: [y, rx, rz, x offset, z offset], squared off by e (1 round, 0.5 boxy). j = 0.5 is ahead (+X), 0.75 to the eye
  loft(F, rings, M, g, o = {}) { const m = o.m || 20, e = o.e ?? 1, V = rings.map((r) => Array.from({ length: m + 1 }, (_, j) => { const a = (j / m) * 2 * Math.PI - Math.PI, c = Math.cos(a), s = Math.sin(a); return F.at((r[3] || 0) + Math.sign(c) * Math.abs(c) ** e * r[1], r[0], (r[4] || 0) + Math.sign(s) * Math.abs(s) ** e * r[2]); })); this.mesh(V, M, g, { wrap: true, flat: o.flat }); for (const [R, k] of [[V[0], 0], [V[V.length - 1], 1]]) if (!o.open) { const c = R.slice(1).reduce((a, p) => add(a, p, 1 / m), [0, 0, 0]); this.mesh([R.map(() => c), R], o.cap || M, g, { flat: true }); } }
  // a plate: an outline in a frame's X, Y, h thick on Z, its edges bevelled by `bev`, its face domed by `dome`
  plate(F, poly, h, M, g, o = {}) {
    const bev = o.bev ?? 1, det = F.X[0] * F.Y[1] - F.X[1] * F.Y[0], back = F.Z[2] < 0, face = add(F.o, F.Z, back ? -h : h), Z = back ? mul(F.Z, -1) : F.Z, q = { n: null };
    const side = []; for (let i = 0; i < poly.length; i++) { const a = poly[i], b = poly[(i + 1) % poly.length]; side.push([[F.at(a[0], a[1], -h), F.at(b[0], b[1], -h)], [F.at(a[0], a[1], h), F.at(b[0], b[1], h)]]); } for (const s of side) this.mesh(s, M, g, { flat: true });
    if (Math.abs(det) < 0.05) return; const P = poly.map((p) => add(add(face, F.X, p[0]), F.Y, p[1])), [x0, y0, x1, y1] = this._box(P, 0); let cx = 0, cy = 0, R = 0; for (const p of poly) { cx += p[0] / poly.length; cy += p[1] / poly.length; } for (const p of poly) R = Math.max(R, Math.hypot(p[0] - cx, p[1] - cy));
    for (let Y = y0; Y <= y1; Y++) for (let X = x0; X <= x1; X++) { const px = (X + 0.5) / S - this.ox, py = (Y + 0.5) / S - this.oy, dx = px - face[0], dy = py - face[1], u = (dx * F.Y[1] - dy * F.Y[0]) / det, v = (F.X[0] * dy - F.X[1] * dx) / det; let inn = false, D = 1e9, ex = 0, ey = 0;
      for (let i = 0, j = poly.length - 1; i < poly.length; j = i++) { const a = poly[i], b = poly[j]; if ((a[1] > v) !== (b[1] > v) && u < ((b[0] - a[0]) * (v - a[1])) / (b[1] - a[1]) + a[0]) inn = !inn; const wx = b[0] - a[0], wy = b[1] - a[1], t = clamp(((u - a[0]) * wx + (v - a[1]) * wy) / (wx * wx + wy * wy || 1)), qx = a[0] + wx * t - u, qy = a[1] + wy * t - v, d = Math.hypot(qx, qy); if (d < D) { D = d; ex = qx; ey = qy; } } if (!inn) continue;
      const i = Y * this.W + X, z = face[2] + F.X[2] * u + F.Y[2] * v; if (z <= this.z[i]) continue; let nx = 0, ny = 0; if (D < bev && D > 1e-4) { const k = (1 - D / bev) * 1.1; nx = (ex / D) * k; ny = (ey / D) * k; } if (o.dome) { nx += ((u - cx) / R) * o.dome; ny += ((v - cy) / R) * o.dome; } let n = norm(add(add(Z, F.X, nx), F.Y, ny)); if (n[2] < 0) n = [n[0], n[1], 0.01]; q.n = n; q.a = u; q.b = v; q.d = D; q.x = px; q.y = py; const c = this.tone(M, q); if (c) { this.z[i] = z; this.c[i] = c; this.g[i] = g; } }
  }
  // the pixels, then the lines between parts, then the outline
  resolve(o = {}) {
    const need = o.need ?? 0.45, w = this.w, h = this.h, I = new Img(w, h), G = new Uint8Array(w * h), D = new Float32Array(w * h).fill(-1e9), n = S * S, cs = new Uint32Array(n), cn = new Uint8Array(n), cz = new Float32Array(n), cg = new Uint8Array(n);
    for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { let k = 0, tot = 0; for (let b = 0; b < S; b++) for (let a = 0; a < S; a++) { const i = (y * S + b) * this.W + x * S + a, c = this.c[i]; if (!c) continue; tot++; let e = 0; while (e < k && cs[e] !== c) e++; if (e === k) { cs[k] = c; cn[k] = 0; cz[k] = -1e9; k++; } cn[e]++; if (this.z[i] > cz[e]) { cz[e] = this.z[i]; cg[e] = this.g[i]; } }
      if (tot < n * need) continue; let B = 0; for (let e = 1; e < k; e++) if (cn[e] > cn[B] || (cn[e] === cn[B] && cz[e] > cz[B])) B = e; const j = y * w + x; I.d[j] = cs[B]; G[j] = cg[B]; D[j] = cz[B]; }
    const src = I.d.slice(), gap = o.gap ?? 1.4;   // where one part passes before another, the one behind darkens along the line
    if (!o.noLines) for (let y = 1; y < h - 1; y++) for (let x = 1; x < w - 1; x++) { const j = y * w + x; if (!src[j]) continue; let drop = 0; for (const k of [j - 1, j + 1, j - w]) if (src[k] && G[k] !== G[j] && D[k] > D[j] + gap) drop = Math.max(drop, D[k] > D[j] + 4 ? 2 : 1); if (drop && !(o.keep && o.keep.has(src[j]))) I.d[j] = shift(src[j], -drop); }
    // orphans: a pixel unlike all its neighbours takes the colour of most of them
    const t = I.d.slice(); for (let y = 1; y < h - 1; y++) for (let x = 1; x < w - 1; x++) { const j = y * w + x, c = t[j]; if (!c || (o.keep && o.keep.has(c))) continue; let same = 0; const m = new Map(); for (let b = -1; b <= 1; b++) for (let a = -1; a <= 1; a++) { if (!a && !b) continue; const e = t[j + b * w + a]; if (e === c) same++; if (e) m.set(e, (m.get(e) || 0) + 1); } if (!same && m.size) { let q = 0, e = c; for (const [k, v] of m) if (v > q) { q = v; e = k; } I.d[j] = e; } }
    if (!o.noOutline) I.outline((x, y, l, r, u, d) => { const a = d && !u ? rampOf(d) : null; return a && a.i >= 4 ? a.R[0] : INK; });
    this.depth = D; this.group = G; return I;
  }
}
