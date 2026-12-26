// The Heir. What the nerve grew after it had worn a pilot long enough to know the shape: his stance, his armour in bone,
// his cannon in teeth. Everything of his is there and none of it is right.
import { P } from './pal.mjs';
import { Vol, stuff, frame, turn, bone, add, sub, mul, mix, norm } from './vol.mjs';
import { solve, clips as base, play, POSE } from './man.mjs';
const K = P.chitin, F_ = P.sinew, R = P.blood;
export const BODY = { UA: 9.4, FA: 10.4, TH: 17, SH: 16.8, ANK: 3.2, TOR: 16, SHO: 13.4, OUT: 6.8, HIPW: 3, HEAD: 21.6 };
const W = (m, fn) => ({ ...m, fn }), bn = stuff(K, { spec: 0.975, lo: 1, rim: 1, cuts: [0, 0.34, 0.66, 0.88] }), bnD = stuff(K, { lo: 0, hi: 4, cuts: [0.1, 0.5, 0.82] }), sin = stuff(F_, { lo: 0, hi: 4, cuts: [0.05, 0.42, 0.78], fn: (q, i) => (q.s !== undefined && Math.abs(((q.s * 2.2 + q.u * 0.7) % 1) - 0.4) < 0.1 ? i - 1 : i) }), fire = stuff(R, { glow: 1, hi: 5 });
function leg(Q, l, far) {
  Q.dim = far ? 1.6 : 0; const g = far ? 1 : 6, T = bone(l.root, l.knee), S = bone(l.knee, l.ank), L = S.len; Q.tube([l.root, mix(l.root, l.knee, 0.4), l.knee], [4, 3.6, 2], sin, g);
  Q.loft(T, [[1, 1.8, 2.4, 1.8, 0.6], [5, 2.9, 3.2, 1.5, 0.5], [10, 1.8, 2, 1.4, 0.2], [13, 0.6, 0.8, 1.6, 0]], bn, g + 1, { m: 12 });
  Q.tube([l.knee, mix(l.knee, l.ank, 0.4), l.ank], [2.1, 2.7, 1.5], sin, g); Q.loft(S, [[-3.4, 0.5, 0.7, 2.6], [-0.4, 2.2, 2.5, 1.2], [5, 2.6, 2.8, 0.9], [L - 4, 1.4, 1.8, 0.8], [L - 1, 1.6, 1.6, 0.6]], W(bn, (q, i) => ((q.i * 4.2) % 1 < 0.14 && q.i > 0.3 ? i - 1 : i)), g + 1, { m: 12 });
  const f = turn(frame(l.ank), { pitch: l.pitch }); for (const [z, x, y] of [[-1.6, 7.4, 2.6], [1.5, 7.8, 2.6], [0, -4.4, 2.4]]) Q.tube([f.at(0, 0.4, 0), f.at(x * 0.55, 1.1, z), f.at(x, y, z * 1.3)], [2, 1.6, 0.55], bn, g + 1); Q.dim = 0;
}
export const muzzle = (sk) => add(sk.aN.hand, sk.dir, 9);
export function draw(pose, { hot = 0 } = {}) {
  const Q = new Vol(112, 108, 56, 88), sk = solve(pose, BODY), { che, pel, head } = sk, s = 1 - (pose.sq || 0), br = (pose.br || 0) * 0.3;
  leg(Q, sk.lF, true); leg(Q, sk.lN, false);
  Q.loft(pel, [[-4, 3.2, 4.4], [0, 3.8, 4.8], [3, 2.2, 2.6]], sin, 3, { m: 16 }); for (const z of [-3.4, 3.4]) Q.plate(turn(frame(pel.at(0.6, -2.4, z), pel.X, pel.Y, pel.Z), { yaw: z * 5 }), [[-3, -2], [3.6, -1.6], [2.4, 2.4], [-0.4, 7.6], [-1.6, 3], [-4, 1]], 0.7, bn, 4, { bev: 1.3 });
  // the spine shows; the ribs close over what burns in him
  Q.tube([pel.at(-1, -2, 0), che.at(-1.4, -6, 0), che.at(-1.8, -13 * s, 0)], [2.9, 2.7, 3.6], sin, 5); Q.ball(che, [1.2, -10.6 * s, 0], [3.4 + br, 4, 4], fire, 5);
  for (let i = 0; i < 4; i++) for (const z of [-1, 1]) { const y = (-13.8 + i * 2.7) * s, w = [6.2, 6, 5, 3.8][i], d = [4.6, 5.2, 4.7, 3.7][i] + br; Q.tube([che.at(-3.4, y + 0.4, z * 1.4), che.at(-1, y + 0.2, z * w), che.at(d * 0.7, y + 1, z * w * 0.78), che.at(d + 0.6, y + 2.2, z * 1.1)], [1.5, 1.6, 1.4, 0.8], bn, 10 + i); }
  Q.loft(che, [[-17 * s, 1.9, 2.4], [-14.8 * s, 3.4, 6.2, -0.4], [-12.6 * s, 3.2, 6, -1.4]], bnD, 9, { m: 18 }); for (let i = 0; i < 4; i++) Q.tube([che.at(-3.2, (-15 + i * 3.6) * s, 0), che.at(-6.6 + i * 0.4, (-16.4 + i * 3.8) * s, 0.4)], [1.5, 0.4], bn, 14 + (i & 1));
  Q.tube([che.at(0, -14 * s, 0), head.at(-1.4, 2, 0)], [2.5, 2.2], sin, 5);
  // his helmet, grown: a long skull, three slits for a visor, the two blades as horns, and a jaw that opens both ways
  const gape = pose.gape || 0; Q.ball(head, [-1.8, -1, 0], [7.4, 5.1, 4.4], W(bn, (q, i) => { const [x, y, z] = q.p, a = Math.abs(z); if (x > 0.36 && y > -0.36 && y < 0.5) { const f = Math.atan2(z, x) * 1.0; for (const c of [-0.62, 0, 0.62, 1.15]) if (Math.abs(f - c) < 0.13) return R[y < -0.1 ? 4 : 3]; return K[y < -0.24 ? 4 : 1]; } if (Math.abs(y + 0.15 + x * 0.25) < 0.07 && x < 0.1) return i - 2; return i; }), 20);
  for (const z of [-1, 1]) { Q.dim = z < 0 ? 1.6 : 0; Q.tube([head.at(1.8, 2, 2.6 * z), head.at(4.4 + gape, 4.4 + gape * 1.2, (2.6 + gape) * z), head.at(5.6 + gape * 0.4, 6.8 + gape * 1.4, 0.9 * z)], [1.8, 1.4, 0.6], bn, 21); Q.tube([head.at(-1, -3, 3.4 * z), head.at(-6, -6.4, 4.6 * z), head.at(-12, -7.6, 4.8 * z), head.at(-16.4, -5.6, 4 * z)], [2, 1.7, 1.2, 0.4], W(bn, (q, i) => (q.u > 0.72 ? K[2] : (q.u * 9) % 1 < 0.2 ? i - 1 : i)), 22); } Q.dim = 0; if (gape > 0.5) Q.ball(head, [3, 3, 0], [2, 1.8, 1.6], fire, 21);
  // far arm: three hooks for a hand
  const claw = (a, H, g) => { for (const k of [-1, 0, 1]) Q.tube([H.at(0, H.len, k), H.at(1.8 + k * 0.6, H.len + 3.4, k * 1.9), H.at(0.4 + k, H.len + 7, k * 1.6)], [1.5, 1.1, 0.4], bn, g); };
  Q.dim = 1.6; let a = sk.aF, H = bone(a.el, a.hand); Q.tube([a.sh, a.el, a.hand], [2.7, 2, 1.7], sin, 23); Q.loft(H, [[-3.6, 0.5, 0.6, -1.8], [0, 2, 2.1, -0.6], [5, 2.2, 2.4, -0.3], [9, 1.5, 1.6]], bn, 24, { m: 12 }); claw(a, H, 24); Q.ball(che, [-0.2, -13.4 * s, -7.2], [3.6, 3.4, 3], bn, 25); Q.dim = 0;
  // near arm: the cannon, a thing with a mouth
  a = sk.aN; H = bone(a.el, a.hand); const L = H.len; Q.tube([a.sh, a.el], [2.9, 2.5], sin, 26); Q.loft(H, [[-3, 1.6, 1.6], [0, 3.6, 3.4], [4, 4.3, 4], [8, 3.4, 3.3], [L + 3, 2.7, 2.7]], sin, 27, { m: 16 });
  for (let i = 0; i < 4; i++) { const t = (i / 4) * 2 * Math.PI + 0.75, c = Math.cos(t), z = Math.sin(t); Q.tube([H.at(c * 2.8, -1.5, z * 2.8), H.at(c * 4.2, 3.4, z * 4), H.at(c * 3.9, L + 1.5, z * 3.8), H.at(c * 4.2, L + 6, z * 4), H.at(c * 2.3, L + 9.4, z * 2.2)], [1, 1.8, 1.5, 1.5, 0.5], bn, 28 + (i & 1)); }
  Q.ball(H, [0, L + 4.4, 0], [2.6, 3, 2.6], stuff(R, { glow: 1, hi: hot ? 6 : 5 }), 27); Q.ball(H, [0, 4, 3.4], [1.5, 2.2, 1.4], fire, 30);
  const p0 = frame(add(a.sh, che.Y, -0.8), che.X, che.Y, che.Z); Q.ball(p0, [0, 0.8, 0.8], [4.6, 4.5, 3.8], W(bn, (q, i) => (Math.abs(((q.p[1] * 2.4 + 9) % 1) - 0.5) < 0.12 ? i - 1 : i)), 31, (p) => p[1] < 0.6); Q.tube([p0.at(-1, -2.4, 1), p0.at(-4.4, -6, 1.4), p0.at(-9.6, -7.6, 1.2)], [1.8, 1.3, 0.4], bn, 32);
  return { Q, sk };
}
const HEAL = [[0, { hip: [-2, 26], lean: 16, yaw: 44, nF: [-10, 3.2, 0], fF: [9, 3.2, 0], nH: [3, 15, 5], fH: [8, 9, 4], hp: 24, gape: 0 }], [0.5, { hip: [-2, 23], lean: 26, yaw: 40, nF: [-12, 3.2, 0], fF: [10, 3.2, 0], nH: [5, 14, 5], fH: [6, 6, 5], hp: 34, gape: 1 }], [1, { hip: [-2, 30], lean: -14, yaw: 56, nF: [-10, 3.2, 0], fF: [10, 3.2, 0], nH: [-10, 10, 6], fH: [12, 2, -5], hp: -30, gape: 3 }]];
const LUNGE = [[0, { hip: [-6, 25], lean: 14, yaw: 56, yawP: 30, nF: [-13, 3.2, 0], fF: [6, 3.2, 0], nH: [-10, 9, 5], fH: [-6, -6, -2], hp: -10, gape: 0.6 }], [0.35, { hip: [-8, 22], lean: 22, yaw: 66, yawP: 36, nF: [-15, 3.2, 0], fF: [5, 3.2, 0], nH: [-12, 10, 5], fH: [-10, -10, -2], hp: -14, gape: 1.6 }], [0.55, { hip: [9, 24], lean: 34, yaw: -10, yawP: 4, nF: [-14, 6, 40], fF: [20, 3.2, 0], nH: [-10, 8, 5], fH: [18, 1, 3], hp: -26, gape: 3 }], [0.75, { hip: [10, 24], lean: 36, yaw: -30, yawP: -4, nF: [-13, 6, 40], fF: [21, 3.2, 0], nH: [-11, 7, 5], fH: [14, 11, 5], hp: -24, gape: 2 }], [1, { hip: [2, 29], lean: 12, yaw: 26, yawP: 16, nF: [-10, 3.2, 0], fF: [11, 3.2, 0], nH: [2, 14, 4], fH: [8, 12, 0], hp: -4, gape: 0 }]];
export function clips() { const o = base(), put = (n, k, f) => { for (let i = 0; i < k; i++) o[`${n}.${i}`] = { pose: f(i / Math.max(1, k - 1), i) }; }; put('heal', 8, (t) => play(HEAL, t)); put('lunge', 10, (t) => play(LUNGE, t)); put('taunt', 8, (t) => ({ ...POSE.idle(0), hip: [0, 32.4], aim: undefined, nH: [3 + Math.sin(t * 3.14) * 6, 13 - Math.sin(t * 3.14) * 18, 4], fH: [7, 12, 0], hp: -12 * Math.sin(t * 3.14), hy: 34, gape: 3 * Math.sin(t * 3.14) })); put('reel', 4, (t) => ({ ...POSE.land(0), hip: [-4, 22 + t], lean: 28 - t * 4, aim: undefined, nH: [4, 16, 5], fH: [7, 13, 2], hp: 26 + t * 6, gape: 1.4 })); return o; }
export const KEEP = new Set([R[4], R[5], R[6]]), CELL = [84, 82];
export function render(pose, o) { const r = draw(pose, o), img = r.Q.resolve({ keep: KEEP }); return { img, sk: r.sk, ox: r.Q.ox, oy: r.Q.oy }; }
