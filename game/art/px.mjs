// The pixel core of the painters: indexed-colour pictures made of whole pixels, noise, and a PNG writer. No dependencies.
import zlib from 'node:zlib';
import fs from 'node:fs';
import path from 'node:path';
export const C = (h) => { const n = parseInt(h.slice(1, 7), 16), a = h.length > 7 ? parseInt(h.slice(7, 9), 16) : 255; return ((a << 24) | ((n & 255) << 16) | (n & 0xff00) | (n >> 16)) >>> 0; };
export const ramp = (...h) => h.map(C);
export const clamp = (v, a = 0, b = 1) => (v < a ? a : v > b ? b : v);
export const lerp = (a, b, t) => a + (b - a) * t;
export const smooth = (t) => { t = clamp(t); return t * t * (3 - 2 * t); };
export const hash = (x, y = 0, s = 0) => { let h = (Math.imul(x | 0, 374761393) + Math.imul(y | 0, 668265263) + Math.imul(s | 0, 1442695041)) | 0; h = Math.imul(h ^ (h >>> 13), 1274126177); return ((h ^ (h >>> 16)) >>> 0) / 4294967296; };
export const vnoise = (x, y, s = 0) => { const i = Math.floor(x), j = Math.floor(y), u = smooth(x - i), v = smooth(y - j); return lerp(lerp(hash(i, j, s), hash(i + 1, j, s), u), lerp(hash(i, j + 1, s), hash(i + 1, j + 1, s), u), v); };
export const fbm = (x, y, s = 0, o = 4) => { let a = 0.5, v = 0, n = 0; for (let i = 0; i < o; i++) { v += a * vnoise(x, y, s + i * 31); n += a; x *= 2.03; y *= 2.03; a *= 0.5; } return v / n; };
export const rng = (seed) => { let s = seed >>> 0; const f = () => { s = (s + 0x6d2b79f5) >>> 0; let t = Math.imul(s ^ (s >>> 15), s | 1); t ^= t + Math.imul(t ^ (t >>> 7), t | 61); return ((t ^ (t >>> 14)) >>> 0) / 4294967296; }; f.r = (a, b) => a + (b - a) * f(); f.i = (a, b) => Math.floor(a + (b - a + 1) * f()); f.pick = (l) => l[Math.floor(f() * l.length)]; return f; };
const BAY = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5].map((v) => (v + 0.5) / 16);
export const bayer = (x, y) => BAY[((y & 3) << 2) | (x & 3)];
export class Img {
  constructor(w, h) { this.w = w | 0; this.h = h | 0; this.d = new Uint32Array(this.w * this.h); }
  in(x, y) { return x >= 0 && y >= 0 && x < this.w && y < this.h; }
  get(x, y) { return this.in(x, y) ? this.d[y * this.w + x] : 0; }
  px(x, y, c) { x = Math.floor(x); y = Math.floor(y); if (c && this.in(x, y)) this.d[y * this.w + x] = c; return this; }
  rect(x, y, w, h, c) { x = Math.round(x); y = Math.round(y); w = Math.round(w); h = Math.round(h); for (let j = Math.max(0, y); j < Math.min(this.h, y + h); j++) for (let i = Math.max(0, x); i < Math.min(this.w, x + w); i++) { const k = typeof c === 'function' ? c(i, j) : c; if (k) this.d[j * this.w + i] = k; } return this; }
  line(x0, y0, x1, y1, c) { x0 = Math.round(x0); y0 = Math.round(y0); x1 = Math.round(x1); y1 = Math.round(y1); const dx = Math.abs(x1 - x0), dy = -Math.abs(y1 - y0), sx = x0 < x1 ? 1 : -1, sy = y0 < y1 ? 1 : -1; let e = dx + dy; for (let g = 0; g < 9999; g++) { this.px(x0, y0, c); if (x0 === x1 && y0 === y1) break; const e2 = 2 * e; if (e2 >= dy) { e += dy; x0 += sx; } if (e2 <= dx) { e += dx; y0 += sy; } } return this; }
  poly(P, c) { let y0 = 1e9, y1 = -1e9; for (const p of P) { y0 = Math.min(y0, p[1]); y1 = Math.max(y1, p[1]); } const f = typeof c === 'function' ? c : null;
    for (let y = Math.max(0, Math.floor(y0)); y <= Math.min(this.h - 1, Math.ceil(y1)); y++) { const v = y + 0.5, X = []; for (let i = 0; i < P.length; i++) { const a = P[i], b = P[(i + 1) % P.length]; if ((a[1] <= v) !== (b[1] <= v)) X.push(a[0] + ((v - a[1]) / (b[1] - a[1])) * (b[0] - a[0])); } X.sort((p, q) => p - q);
      for (let k = 0; k + 1 < X.length; k += 2) for (let x = Math.max(0, Math.round(X[k])); x < Math.min(this.w, Math.round(X[k + 1])); x++) { const q = f ? f(x, y) : c; if (q) this.d[y * this.w + x] = q; } } return this; }
  ell(cx, cy, rx, ry, c) { const f = typeof c === 'function' ? c : null; for (let y = Math.floor(cy - ry); y <= cy + ry; y++) for (let x = Math.floor(cx - rx); x <= cx + rx; x++) { const u = (x + 0.5 - cx) / rx, v = (y + 0.5 - cy) / ry; if (u * u + v * v <= 1) this.px(x, y, f ? f(x, y, u, v) : c); } return this; }
  blit(s, dx, dy, o = {}) { dx = Math.round(dx); dy = Math.round(dy); for (let y = 0; y < s.h; y++) for (let x = 0; x < s.w; x++) { let c = s.d[y * s.w + (o.flip ? s.w - 1 - x : x)]; if (!c) continue; const X = dx + x, Y = dy + y; if (!this.in(X, Y) || (o.under && this.d[Y * this.w + X]) || (o.on && !this.d[Y * this.w + X])) continue; if (o.map) c = o.map(c, X, Y); if (c) this.d[Y * this.w + X] = c; } return this; }
  crop(x, y, w, h) { const o = new Img(w, h); for (let j = 0; j < h; j++) for (let i = 0; i < w; i++) o.d[j * w + i] = this.get(x + i, y + j); return o; }
  scale(n) { const o = new Img(this.w * n, this.h * n); for (let y = 0; y < o.h; y++) for (let x = 0; x < o.w; x++) o.d[y * o.w + x] = this.d[((y / n) | 0) * this.w + ((x / n) | 0)]; return o; }
  bounds() { let x0 = this.w, y0 = this.h, x1 = -1, y1 = -1; for (let y = 0; y < this.h; y++) for (let x = 0; x < this.w; x++) if (this.d[y * this.w + x]) { if (x < x0) x0 = x; if (x > x1) x1 = x; if (y < y0) y0 = y; if (y > y1) y1 = y; } return x1 < 0 ? null : { x: x0, y: y0, w: x1 - x0 + 1, h: y1 - y0 + 1 }; }
  outline(c) { const s = this.d.slice(), w = this.w, h = this.h, f = typeof c === 'function' ? c : null; for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { const i = y * w + x; if (s[i]) continue; const l = x > 0 && s[i - 1], r = x < w - 1 && s[i + 1], u = y > 0 && s[i - w], d = y < h - 1 && s[i + w]; if (l || r || u || d) this.d[i] = f ? f(x, y, l, r, u, d) : c; } return this; }
  png() {   // indexed when it can be (it nearly always can: master ramps only)
    const idx = new Map(), cols = []; let ok = true; for (const v of this.d) { const k = v >>> 24 ? v : 0; if (!idx.has(k)) { if (cols.length > 255) { ok = false; break; } idx.set(k, cols.length); cols.push(k); } }
    const chunk = (t, d) => { const b = Buffer.concat([Buffer.from(t), d]), l = Buffer.alloc(4), c = Buffer.alloc(4); l.writeUInt32BE(d.length); c.writeUInt32BE(zlib.crc32(b) >>> 0); return Buffer.concat([l, b, c]); };
    const H = Buffer.alloc(13); H.writeUInt32BE(this.w, 0); H.writeUInt32BE(this.h, 4); H[8] = 8; H[9] = ok ? 3 : 6; const bp = ok ? 1 : 4, st = this.w * bp + 1, raw = Buffer.alloc(st * this.h);
    if (ok) for (let y = 0; y < this.h; y++) for (let x = 0; x < this.w; x++) { const v = this.d[y * this.w + x]; raw[y * st + 1 + x] = idx.get(v >>> 24 ? v : 0); }
    else { const b = Buffer.from(this.d.buffer, this.d.byteOffset, this.d.byteLength); for (let y = 0; y < this.h; y++) b.copy(raw, y * st + 1, y * this.w * 4, (y + 1) * this.w * 4); }
    const extra = ok ? [chunk('PLTE', Buffer.from(cols.flatMap((v) => [v & 255, (v >> 8) & 255, (v >> 16) & 255]))), chunk('tRNS', Buffer.from(cols.map((v) => v >>> 24)))] : [];
    return Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), chunk('IHDR', H), ...extra, chunk('IDAT', zlib.deflateSync(raw, { level: 9 })), chunk('IEND', Buffer.alloc(0))]);
  }
  save(f, n = 1) { fs.mkdirSync(path.dirname(f), { recursive: true }); fs.writeFileSync(f, (n > 1 ? this.scale(n) : this).png()); return this; }
}
// characters to pixels
export const grid = (rows, pal) => { const r = Array.isArray(rows) ? rows : rows.trim().split('\n').map((s) => s.trim()), g = new Img(Math.max(...r.map((s) => s.length)), r.length); r.forEach((s, y) => { for (let x = 0; x < s.length; x++) if (s[x] !== '.') g.px(x, y, pal[s[x]]); }); return g; };
// shelves of frames, trimmed, each with the place of its feet
export class Atlas {
  constructor(maxW = 1024) { this.maxW = maxW; this.it = []; this.seen = new Map(); }
  add(name, img, ox = 0, oy = 0, meta = {}) { const b = img.bounds() || { x: 0, y: 0, w: 1, h: 1 }, c = img.crop(b.x, b.y, b.w, b.h); this.it.push({ name, img: c, ox: ox - b.x, oy: oy - b.y, meta }); return this; }
  build() { const o = [...this.it].sort((a, b) => b.img.h - a.img.h); let x = 0, y = 0, r = 0, W = 1; const at = new Map();
    for (const i of o) { if (x + i.img.w + 1 > this.maxW) { x = 0; y += r + 1; r = 0; } at.set(i, [x, y]); x += i.img.w + 1; r = Math.max(r, i.img.h); W = Math.max(W, x); }
    const img = new Img(W, y + r), frames = {}; for (const i of this.it) { const [a, b] = at.get(i); img.blit(i.img, a, b); frames[i.name] = [a, b, i.img.w, i.img.h, i.ox, i.oy, ...(Object.keys(i.meta).length ? [i.meta] : [])]; } return { img, frames }; }
}
