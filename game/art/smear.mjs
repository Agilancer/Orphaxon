// The track of a blow: a hard crescent in four tones, thin and broken where it began, whole where the edge is now.
import { P } from './pal.mjs'; import { clamp, lerp } from './px.mjs';
// centre, outer radius, thickness at the head, angles in degrees (0 ahead, 90 up) from tail to head
export function crescent(img, cx, cy, r, w, a0, a1, R = P.gold, o = {}) {
  const sq = o.sq ?? 1, D = a1 - a0; for (let y = Math.floor(cy - r - 1); y <= cy + r + 1; y++) for (let x = Math.floor(cx - r - 1); x <= cx + r + 1; x++) {
    const dx = x + 0.5 - cx, dy = (y + 0.5 - cy) / sq, d = Math.hypot(dx, dy); if (d > r || d < r - w) continue; let a = (Math.atan2(-dy, dx) * 180) / Math.PI, t = null; for (const k of [-720, -360, 0, 360, 720]) { const q = (a + k - a0) / D; if (q >= 0 && q <= 1) { t = q; break; } } if (t === null) continue;
    const th = w * Math.pow(Math.sin(clamp(t * 1.06) * Math.PI * 0.5), 1.4) * (t > 0.94 ? (1 - t) / 0.06 * 0.6 + 0.4 : 1), k = (r - d) / th; if (k > 1) continue; if (t < 0.34 && (Math.floor(d * 0.8) & 1)) continue;
    const n = R.length - 1, c = k < 0.2 ? R[n] : k < 0.45 ? R[n - 1] : k < 0.75 ? R[n - 2] : (x + y) & 1 && t < 0.7 ? 0 : R[n - 3]; if (c && (o.over || !img.get(x, y))) img.px(x, y, c); } }
export function streaks(img, list, R) { const n = R.length - 1; for (const [x, y, l, dx = 1, dy = 0] of list) for (let i = 0; i < l; i++) { const X = Math.round(x + dx * i), Y = Math.round(y + dy * i); if (!img.get(X, Y)) img.px(X, Y, R[i < l * 0.3 ? n - 3 : i < l * 0.7 ? n - 2 : n]); } }
