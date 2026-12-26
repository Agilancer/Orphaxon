// A man in three dimensions: a pose solved into bones and frames, and every pose the two pilots strike.
// Pose fields: hip [x, height], lean, yaw (chest turned to the eye), yawP (hips), nF / fF near and far foot
// [x, height of the ankle, toe pitch], aim (degrees, 0 ahead, 90 up) for the cannon, rec recoil px, or nH a target for the
// near hand from its shoulder [x, y, z]; fH the far hand's (none: it holds the cannon); hp / hy head pitch and yaw, roll the
// whole body turned about its middle, air: feet are free, br breath, sq squash of the spine.
import { clamp, lerp } from './px.mjs';
import { frame, turn, bone, ik, add, sub, mul, norm, len } from './vol.mjs';
export const B = { UA: 8.6, FA: 9.4, TH: 15.6, SH: 15.2, ANK: 3.2, TOR: 15.5, SHO: 13, OUT: 7, HIPW: 3.2, HEAD: 20.8 };
const rad = Math.PI / 180;
// how high an ankle must be for a foot at this pitch to stand on the floor and not in it
const sole = (a) => { const s = Math.sin(a * rad), c = Math.cos(a * rad); return Math.max(-3 * s + 3.1 * c, 7.6 * s + 3.1 * c, 8 * s + 1 * c); };
export function solve(p, b = B) {
  const lean = p.lean || 0, yaw = p.yaw ?? 32, yawP = p.yawP ?? yaw * 0.55, H = [p.hip[0], -p.hip[1], 0];
  const base = frame(H), pel = turn(turn(base, { pitch: lean * 0.45 }), { yaw: yawP }), che = turn(turn(base, { pitch: lean }), { yaw }), sq = 1 - (p.sq || 0);
  const at = (y, x = 0, z = 0) => che.at(x, -y * sq, z), neck = at(b.TOR);
  const sN = at(b.SHO + (p.shN || 0), p.shx || 0, b.OUT), sF = at(b.SHO + (p.shF || 0), 0, -b.OUT);
  const hf0 = turn(turn(frame(neck), { pitch: lean * 0.3 + (p.hp || 0) }), { yaw: p.hy ?? 22 }), headC = add(neck, hf0.dir(0.6 + lean * 0.02, -(b.HEAD - b.TOR), 0)), head = frame(headC, hf0.X, hf0.Y, hf0.Z);
  const leg = (z, f, sgn) => { const root = pel.at(0, 0.5, z), h = p.air ? f[1] : Math.max(f[1], sole(f[2] || 0)), t = [f[0], -h, z * 0.75 + (f[3] || 0)], pole = [Math.cos((f[4] || 0) * rad), Math.sin((f[4] || 0) * rad) * -1, sgn * 0.12], r = ik(root, t, b.TH, b.SH, pole); return { root, knee: r.mid, ank: r.end, pitch: f[2] || 0 }; };
  const lN = leg(b.HIPW, p.nF, 1), lF = leg(-b.HIPW, p.fF, -1);
  let aN, dir = null;
  if (p.aim !== undefined) { const a = p.aim * rad; dir = [Math.cos(a), -Math.sin(a), 0]; const perp = [-dir[1], dir[0], 0], up = norm(add(add(mul(dir, p.reach ?? 0.55), perp, p.aim > 120 ? -1 : 1), [0, 0, 0.28])), el = add(add(sN, up, b.UA), dir, -(p.rec || 0)); aN = { sh: sN, el, hand: add(el, dir, b.FA) }; }
  else { const h = p.nH || [2, 15, 2], r = ik(sN, add(sN, h), b.UA, b.FA, [-1, 0.5, 0.5]); aN = { sh: sN, el: r.mid, hand: r.end }; dir = norm(sub(r.end, r.mid)); }
  let aF; if (p.fH) { const r = ik(sF, add(sF, p.fH), b.UA, b.FA, p.fP || [-1, 0.6, -0.4]); aF = { sh: sF, el: r.mid, hand: r.end }; } else { const n = [-dir[1], dir[0], 0], t = add(add(add(aN.el, dir, b.FA * 0.72), n, dir[0] < -0.5 ? -2.5 : 2.6), [0, 0, -3.5]), r = ik(sF, t, b.UA, b.FA, [-0.2, 1, -0.6]); aF = { sh: sF, el: r.mid, hand: r.end }; }
  const sk = { p, pel, che, head, neck, hip: H, aN, aF, lN, lF, dir, roll: p.roll || 0 };
  if (p.roll) { const c = add(H, che.dir(0, -(p.rc ?? 6))), C = Math.cos(p.roll * rad), Sn = Math.sin(p.roll * rad), V = (v) => [v[0] * C - v[1] * Sn, v[0] * Sn + v[1] * C, v[2]], R = (q) => add(c, V(sub(q, c))), F = (f) => frame(R(f.o), V(f.X), V(f.Y), V(f.Z)); sk.pel = F(pel); sk.che = F(che); sk.head = F(head); sk.neck = R(neck); sk.hip = R(H); sk.dir = V(dir); for (const a of [aN, aF]) { a.sh = R(a.sh); a.el = R(a.el); a.hand = R(a.hand); } for (const l of [lN, lF]) { l.root = R(l.root); l.knee = R(l.knee); l.ank = R(l.ank); l.pitch += p.roll; } }
  return sk;
}
// keys to frames: each key is [time 0..1, pose]; numbers and lists run on a curve through them
const cr = (a, b, c, d, t) => 0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t * t * t);
const val = (a, b, c, d, t) => (Array.isArray(b) ? b.map((v, i) => val(a?.[i] ?? v, v, c?.[i] ?? v, d?.[i] ?? c?.[i] ?? v, t)) : typeof b === 'number' ? cr(a ?? b, b, c ?? b, d ?? c ?? b, t) : b);
export function play(keys, t, loop) { let i = 0; while (i < keys.length - 2 && t >= keys[i + 1][0]) i++; const n = keys.length, K = (j) => (loop ? keys[(j + n - 1) % (n - 1)] : keys[clamp(j, 0, n - 1)])[1], a = keys[i], b = keys[i + 1], u = clamp((t - a[0]) / (b[0] - a[0] || 1)), A = K(i - 1), Q = K(i), D = b[1], E = loop && i + 2 >= n ? keys[1][1] : K(i + 2), o = {}; for (const k of new Set([...Object.keys(Q), ...Object.keys(D)])) { const q = Q[k], d = D[k]; if (q === undefined || d === undefined) { if (u < 0.5 ? q !== undefined : d !== undefined) o[k] = u < 0.5 ? q : d; } else o[k] = val(A[k], q, d, E[k], u); } return o; }

// ---------------------------------------------------------------- the poses
export const AIMS = { f: 0, u: 45, up: 90, d: -45, dn: -90 };
const headFor = (a) => ({ hp: a > 60 ? -38 : a > 20 ? -20 : a < -60 ? 30 : a < -20 ? 16 : 0 });
const legRun = (ph) => { ph = ((ph % 1) + 1) % 1; const G = 0.4; if (ph < G) { const u = ph / G; return [lerp(14, -14, u), u > 0.75 ? 3.2 + (u - 0.75) * 9 : 3.2, u < 0.15 ? -10 * (1 - u / 0.15) : u > 0.6 ? (u - 0.6) * 85 : 0]; }
  const K = [[0, [-14, 5.4, 34]], [0.22, [-19, 13, 72]], [0.46, [-10, 17, 62]], [0.7, [6, 13.5, 18]], [0.9, [16, 6.5, -12]], [1, [14, 3.2, -10]]].map(([t, v]) => [t, { v }]); return play(K, (ph - G) / (1 - G)).v; };
export const STRIDE = 28 / 0.4;   // px of ground in one whole run cycle
export const POSE = {
  idle: (t, o = {}) => { const s = Math.sin(t * 2 * Math.PI), c = Math.cos(t * 2 * Math.PI); return { hip: [-0.5, 32.4 + s * 0.45], lean: 4 - s * 0.6, yaw: 40, yawP: 26, nF: [-7.5, 3.2, 0], fF: [7, 3.2, 0], aim: -26 - s * 2, fH: [5, 12.5 + s * 0.5, 0], hy: 26, hp: 1 + c * 1, br: s, ...o }; },
  stand: (t, a, rec = 0) => { const s = Math.sin(t * 2 * Math.PI); return { hip: [-1.5 - rec * 0.4, 31.2 + s * 0.4], lean: (a > 60 ? -8 : a > 20 ? -3 : a < -20 ? 10 : 5) - rec, yaw: 34, yawP: 24, nF: [-9, 3.2, 0], fF: [8.5, 3.2, 0], aim: a, rec, br: s, hy: 20, ...headFor(a) }; },
  run: (t, a) => { const bob = Math.cos((t - 0.2) * 4 * Math.PI), sw = Math.cos((t - 0.05) * 2 * Math.PI), p = { hip: [0, 30.6 - bob * 1.5], lean: a === undefined ? 19 : a > 20 ? 9 : 14, yaw: 26 + sw * (a === undefined ? 16 : 5), yawP: 10 - sw * 15, nF: legRun(t), fF: legRun(t + 0.5), hy: 16 }; if (a === undefined) return { ...p, nH: [2 - sw * 11, 11.5 - Math.abs(sw) * 1.5 - (sw < 0 ? 3 : 0), 3], fH: [2 + sw * 11, 11.5 - Math.abs(sw) * 1.5 - (sw > 0 ? 4 : 0), -2], hp: -8 }; return { ...p, aim: a, ...headFor(a) }; },
  crouch: (t, a, rec = 0) => ({ hip: [-3 - rec * 0.4, 19.2 + Math.sin(t * 6.28) * 0.35], lean: a > 60 ? -4 : a > 20 ? 2 : 12, yaw: 32, yawP: 16, nF: [-13, 4.6, 52], fF: [8, 3.2, 0], aim: a, rec, hy: 18, ...headFor(a), sq: 0.04 }),
  slide: (t) => ({ hip: [-6, 10.5], lean: -48 + t * 5, yaw: 40, yawP: 30, nF: [17, 4 + t, -14], fF: [9, 5, -4, 0, 60], aim: 4, hy: 24, hp: 34, fH: [-10, 9, -3], air: 1 }),
  rise: (t, a) => ({ hip: [0, 32], lean: a === undefined ? 8 : 5, yaw: 32, nF: [-8 - t * 2, 6 + t * 2, 48], fF: [8, 17 + t * 2, 16], air: 1, ...(a === undefined ? { nH: [-6, 11, 3], fH: [9, -8, -3], hp: -14 } : { aim: a, ...headFor(a) }) }),
  apex: (t, a) => ({ hip: [0, 32], lean: 6, yaw: 32, nF: [-10, 11, 44], fF: [7, 14, 18], air: 1, ...(a === undefined ? { nH: [-7, 9, 4], fH: [10, 2, -3], hp: -2 } : { aim: a, ...headFor(a) }) }),
  fall: (t, a) => ({ hip: [0, 32], lean: a === undefined ? 2 : 6, yaw: 34, nF: [-9 + t, 8 + t, 30], fF: [6, 6 + t * 2, 14], air: 1, ...(a === undefined ? { nH: [-9, 2 - t * 2, 5], fH: [10, -4 - t * 2, -3], hp: 10 } : { aim: a, ...headFor(a) }) }),
  spin: (t) => ({ hip: [0, 27], lean: 38, yaw: 14, yawP: 8, nF: [6, 14, 26], fF: [9, 17, 22], nH: [8, 11, 3], fH: [9, 11, -3], hp: 30, sq: 0.1, roll: t * 360 + 10, rc: 3, air: 1 }),
  dash: (t) => ({ hip: [-1 + t * 2, 24], lean: 76, yaw: 30, yawP: 12, nF: [-29, 17 + t * 2, 76], fF: [-19, 9 + t, 66], nH: [-9, 9, 3], fH: [-10, 8, -3], hp: -62, air: 1 }),
  wall: (t) => ({ hip: [-6, 29 - t], lean: 6, yaw: 6, yawP: 6, nF: [7.4, 10 - t, -62], fF: [7.4, 21, -66], aim: 180, reach: 0.2, fH: [11, -7 + t, -2], hy: 28, hp: -4, air: 1 }),
  kick: (t) => ({ hip: [2 + t * 3, 31], lean: 24, yaw: 26, nF: [-15 - t * 3, 13, 62], fF: [6, 18, 22], nH: [-8, 9, 3], fH: [11, -6, -3], hp: -14, air: 1 }),
  land: (t) => ({ hip: [0, lerp(23, 31.5, t)], lean: lerp(24, 6, t), yaw: 34, nF: [-9, 3.2, 0], fF: [8, 3.2, 0], aim: lerp(-42, -26, t), fH: [lerp(9, 5, t), 11, -1], hp: -8 }),
  turn: (t) => ({ hip: [0, 31.6], lean: 3, yaw: lerp(78, 58, t), yawP: lerp(74, 50, t), nF: [-5, 3.2, 0], fF: [5, 3.2, 0], aim: -48, fH: [2, 13, -1], hy: lerp(66, 40, t) }),
  hurt: (t) => ({ hip: [-3 - t * 2, 31 - t], lean: -22 + t * 8, yaw: 48, nF: [-6, 6, 16], fF: [11, 9 - t * 3, -18], nH: [-9, 3, 5], fH: [9, -3, -4], hp: -26 + t * 14, air: 1 }),
};
export const MELEE = [[0, { hip: [-3, 28.5], lean: -6, yaw: 60, yawP: 34, nF: [-10, 3.2, 0], fF: [8, 3.2, 0], nH: [-12, 8, 5], fH: [9, 5, -2], hp: 2, hy: 22 }], [0.2, { hip: [-4, 27], lean: -10, yaw: 72, yawP: 40, nF: [-10, 3.2, 0], fF: [9, 3.2, 0], nH: [-13, 10, 5], fH: [11, 2, -2], hp: 4, hy: 22 }], [0.42, { hip: [5, 28], lean: 18, yaw: 0, yawP: 8, nF: [-14, 5, 34], fF: [14, 3.2, 0], nH: [17, -1, 3], fH: [-9, 9, -2], hp: -8, hy: 16 }], [0.6, { hip: [6, 28.6], lean: 12, yaw: -14, yawP: 0, nF: [-13, 5, 34], fF: [14, 3.2, 0], nH: [9, -15, 3], fH: [-11, 8, -2], hp: -14, hy: 16 }], [0.8, { hip: [4, 29.4], lean: 6, yaw: -4, yawP: 8, nF: [-12, 4, 18], fF: [12, 3.2, 0], nH: [6, -12, 4], fH: [-6, 11, -2], hp: -8, hy: 18 }], [1, { hip: [0, 31.4], lean: 5, yaw: 32, yawP: 24, nF: [-9, 3.2, 0], fF: [8, 3.2, 0], nH: [11, 7, 3], fH: [5, 12, -2], hp: 0, hy: 20 }]];
export const DEATH = [[0, { hip: [-2, 31], lean: -18, yaw: 44, nF: [-7, 3.2, 0], fF: [9, 3.2, 0], nH: [-10, 4, 5], fH: [9, -5, -4], hp: -30 }], [0.2, { hip: [-3, 27], lean: 6, yaw: 40, nF: [-10, 4, 20], fF: [7, 3.2, 0], nH: [2, 14, 4], fH: [7, 6, 2], hp: 26 }], [0.42, { hip: [-4, 16], lean: 20, yaw: 36, nF: [-16, 5, 60], fF: [-6, 4.4, 58], nH: [4, 15, 4], fH: [6, 9, 2], hp: 34 }], [0.6, { hip: [-5, 15.4], lean: 26, yaw: 34, nF: [-17, 5, 62], fF: [-7, 4.4, 60], nH: [6, 15, 4], fH: [7, 10, 2], hp: 38 }], [0.82, { hip: [-6, 8], lean: 74, yaw: 20, nF: [-28, 4, 74], fF: [-24, 3.4, 76], nH: [14, 5, 4], fH: [11, 6, -2], hp: 8 }], [1, { hip: [-7, 5.4], lean: 86, yaw: 12, nF: [-32, 3.4, 80], fF: [-29, 3.2, 82], nH: [15, 3.6, 4], fH: [12, 4.4, -2], hp: -6 }]];
// every frame a pilot needs, by name -> pose
export function clips() {
  const o = {}, put = (n, k, f, m) => { for (let i = 0; i < k; i++) o[`${n}.${i}`] = { pose: f(i / k, i), ...m }; };
  put('idle', 8, (t) => POSE.idle(t)); put('run', 12, (t) => POSE.run(t)); put('spin', 8, (t) => POSE.spin(t)); put('slide', 3, (t) => POSE.slide(t)); put('dash', 3, (t) => POSE.dash(t)); put('wall', 2, (t) => POSE.wall(t)); put('kick', 2, (t) => POSE.kick(t)); put('land', 3, (t) => POSE.land(t)); put('turn', 2, (t) => POSE.turn(t)); put('hurt', 3, (t) => POSE.hurt(t));
  put('rise', 2, (t) => POSE.rise(t)); put('apex', 1, (t) => POSE.apex(t)); put('fall', 2, (t) => POSE.fall(t)); put('melee', 10, (t, i) => play(MELEE, i / 9), { smear: 1 }); put('death', 11, (t, i) => play(DEATH, i / 10));
  for (const [k, a] of Object.entries(AIMS)) { if (k !== 'dn') { put(`stand_${k}`, 4, (t) => POSE.stand(t, a)); put(`fire_${k}`, 2, (t, i) => POSE.stand(0, a, i ? 1.2 : 2.6)); put(`duck_${k}`, 2, (t) => POSE.crouch(t, a)); put(`dfire_${k}`, 2, (t, i) => POSE.crouch(0, a, i ? 1.2 : 2.6)); if (k !== 'up') put(`run_${k}`, 12, (t) => POSE.run(t, a)); } put(`rise_${k}`, 1, (t) => POSE.rise(t, a)); put(`apex_${k}`, 1, (t) => POSE.apex(t, a)); put(`fall_${k}`, 1, (t) => POSE.fall(t, a)); }
  return o;
}
