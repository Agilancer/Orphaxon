// Orphaxon. A dark woven suit with violet plate bolted over what matters: brow, breast, shoulder, shin. Gilt only on the edges,
// and worn. The visor is a slit. The reactor has cracked its housing and shows down the breastbone. The right forearm is gone;
// what is there is a cannon, and it ends in two tines. The blades swept off his helmet are the arms of the X: one is snapped.
// The cut cord at the nape and the rags at his back are drawn live by the game (player.js).
import { P } from './pal.mjs';
import { Vol, stuff, frame, turn, bone, add, sub, mul, mix, norm } from './vol.mjs';
import { solve } from './man.mjs';
const V = P.violet, G = P.gold, U = P.suit, K = P.visor;
export const BODY = { UA: 8.8, FA: 9.6, TH: 15.8, SH: 15.6, ANK: 3.2, TOR: 16, SHO: 13.6, OUT: 7.6, HIPW: 3.1, HEAD: 21.4 };
const hard = [0.04, 0.46, 0.76, 0.94];                      // most of a plate lies in shade; only its shoulder catches light
const plate = stuff(V, { spec: 0.986, lo: 1, hi: 5, cuts: hard }), plateD = stuff(V, { lo: 0, hi: 3, cuts: [0.1, 0.6, 0.9] }), gold = stuff(G, { spec: 0.97, lo: 1, hi: 5, cuts: [-0.05, 0.4, 0.75, 0.95] });
const shin = stuff(V, { spec: 0.988, lo: 0, hi: 5, cuts: [-0.16, 0.24, 0.62, 0.88] });
const suit = stuff(U, { lo: 0, hi: 4, cuts: [0.12, 0.5, 0.86], fn: (q, i) => (q.u !== undefined && (q.u * 9) % 1 < 0.3 ? i - 1 : i) }), dark = stuff(U, { lo: 0, hi: 3, cuts: [0.25, 0.74] }), seam = stuff(G, { glow: 1, hi: 6 });
const GR = { legF: 1, bootF: 2, pel: 3, tor: 4, che: 5, legN: 6, bootN: 7, head: 8, crest: 9, jaw: 10, armF: 11, handF: 12, padF: 13, armN: 14, gun: 15, padN: 16, pack: 17, gem: 18, belt: 19, knee: 20, tas: 21, tine: 22 };
const W = (m, fn) => ({ ...m, fn }), edge = (l) => G[l > 0.86 ? 5 : l > 0.5 ? 4 : l > 0.05 ? 3 : 2];
function leg(Q, l, far) {
  Q.dim = far ? 1.4 : 0; const g = far ? GR.legF : GR.legN, b = far ? GR.bootF : GR.bootN, T = bone(l.root, l.knee), S = bone(l.knee, l.ank), L = S.len;
  Q.tube([l.root, mix(l.root, l.knee, 0.4), l.knee], [3.7, 3.1, 2.1], suit, g);
  // a narrow plate down the outside of the thigh, split by a dark line
  Q.loft(T, [[3, 1.2, 1.6, 1.6, 1.3], [5.4, 2.5, 2.7, 1.3, 1.1], [9, 2.2, 2.5, 1.2, 0.8], [12, 0.7, 0.9, 1.7, 0.3]], W(shin, (q, i) => (Math.abs(q.j - 0.68) < 0.035 ? V[0] : i)), g, { m: 14, e: 0.8 });
  // the greave: a keel down the shin, a spur behind, gilt only along the keel
  Q.loft(S, [[1.2, 2.2, 2.5, 0.2], [4, 3.3, 3.1, -0.3], [7.8, 2.8, 2.7, -0.4], [L - 3, 1.8, 2, 0], [L + 0.4, 2.7, 2.5, 0.2]], W(shin, (q, i) => (q.i > 0.74 && q.i < 0.84 ? U[0] : q.i > 0.84 && q.i < 0.93 ? edge(q.l - 0.2) : Math.abs(q.j - 0.5) < 0.05 && q.i < 0.72 ? edge(q.l) : Math.abs(q.j - 0.7) < 0.03 && q.i > 0.16 && q.i < 0.66 ? V[0] : i)), b, { m: 16, e: 0.72 });
  Q.plate(frame(S.at(-2.2, 3.4, 0.6), S.X, S.Y, S.Z), [[0.4, -1.6], [-2.6, -4], [-1.8, 0.8], [-0.4, 5.4], [1, 3]], 0.8, plateD, b, { bev: 0.8 });
  // the knee: a cap that comes to a point over the joint
  Q.plate(frame(bone(l.knee, l.ank).at(1.9, -0.4, 0.8), S.Z, S.Y, S.X), [[-2.2, -0.6], [0, -4.8], [2.2, -0.6], [1.4, 2.6], [-1.4, 2.6]], 1.3, W(plate, (q, i) => (q.b < -1.7 ? G[q.l > 0.5 ? 5 : 4] : q.d < 0.7 ? edge(q.l - 0.1) : i)), GR.knee, { bev: 1.2 }); Q.ball(bone(l.knee, l.ank), [1.4, -0.2, 0.3], [2.4, 2.9, 2.6], plate, GR.knee);
  const f = turn(frame(l.ank), { pitch: l.pitch }); Q.loft(f, [[-1.8, 2.5, 2.4, 0], [0.4, 4.4, 2.7, 1.8], [1.7, 5.8, 2.7, 2.8], [2.2, 6, 2.8, 2.9]], W(shin, (q, i) => (q.n[0] > 0.4 && q.i > 0.45 ? edge(q.l) : i)), b, { m: 16, e: 0.7 }); Q.loft(f, [[2, 6.1, 2.9, 2.8], [3.1, 5.8, 2.8, 2.7]], stuff(U, { lo: 0, hi: 1, cuts: [0.6] }), b, { m: 14, e: 0.7 }); Q.dim = 0;
}
// the shoulder: three lames, each under the last, the top one drawn out behind into a blade
function pad(Q, sh, F, far, el) {
  Q.dim = far ? 1.4 : 0; const d = norm(sub(el, sh)), Y = norm(add(mul(F.Y, 1.2), d, 0.9)), f = bone(add(sh, F.Y, -0.8), add(sh, Y, 5), far ? mul(F.Z, -1) : F.Z), g = far ? GR.padF : GR.padN;
  for (const [y, r, k] of [[4.8, 3.6, 2], [2.2, 4.6, 1], [-0.8, 5.5, 0]]) Q.ball(f, [0, y, 0.8], [r, r * 0.9, r * 0.84], W(k === 2 ? plateD : plate, (q, i) => (q.p[1] > 0.34 ? (q.p[1] < 0.54 ? (k === 0 ? edge(q.l - 0.1) : V[0]) : null) : i)), g, (p) => p[1] < 0.54);
  if (!far) { const H = frame(f.at(-1, -2, 2.4), F.X, F.Y, F.Z); Q.plate(H, [[4, 0.4], [1, -3.2], [-5, -5.6], [-13.6, -6.8], [-7.6, -2.6], [-4, 0.8], [0, 2.6]], 1, W(plate, (q, i) => (q.a < -11 ? G[4] : q.b < -1.6 && q.d < 0.8 ? i + 2 : i - 1)), g, { bev: 1.2 }); }
  else Q.plate(frame(f.at(-1, -2.4, 1), F.X, F.Y, F.Z), [[3, 0], [-1, -3.4], [-7.4, -6], [-3.8, 0]], 0.8, plate, g, { bev: 1 });
  Q.dim = 0;
}
export const muzzle = (sk) => add(sk.aN.hand, sk.dir, 9);
export function gun(Q, a, dir, hot = 0) {
  const F = bone(a.el, a.hand, [0, 0, 1]), L = F.len, up = F.X[1] > 0 || (F.X[1] === 0 && F.X[0] < 0) ? -1 : 1, B = frame(F.o, F.Y, mul(F.X, up), F.Z), top = (y, n) => B.at(y, -n, 0);
  // where the arm stops: a cuff, a spur back over the elbow
  Q.loft(F, [[-2.6, 2.5, 2.5], [-0.6, 3.7, 3.5], [2.8, 4, 3.8], [4.4, 3, 3]], W(plate, (q, i) => (q.i > 0.7 && q.i < 0.86 ? edge(q.l - 0.1) : i)), GR.gun, { m: 16, e: 0.74 });
  Q.plate(frame(top(0, 2.6), B.X, B.Y, B.Z), [[4, 1.2], [1, -1.6], [-7.6, -2.6], [-3, 1.4]], 1, W(plate, (q, i) => (q.a < -5.4 ? G[4] : q.d < 0.7 ? i + 1 : i)), GR.gun, { bev: 1 });
  // the breech burns through two slots; then a long flat-sided barrel with a dark groove down it
  Q.loft(F, [[4, 2.8, 2.8], [7, 2.8, 2.8]], W(dark, (q, i) => ((q.i * 2) % 1 > 0.5 ? G[hot ? 6 : q.n[2] > 0.5 ? 5 : 3] : U[0])), GR.gun, { m: 14 });
  Q.loft(F, [[6.4, 3.4, 3.1], [7.6, 3.9, 3.5], [L + 2.6, 3.3, 3], [L + 3.6, 2.4, 2.2]], W(plate, (q, i) => (q.i < 0.08 ? V[0] : Math.abs(q.j - 0.75) < 0.055 && q.i > 0.2 && q.i < 0.86 ? U[0] : q.i > 0.9 ? U[1] : i)), GR.gun, { m: 16, e: 0.6 });
  // two tines, dark, with the light held between them
  Q.ball(F, [0, L + 5.4, 0], [1.3, 3.6, 1.3], stuff(K, { glow: 1, hi: hot ? 6 : 4 }), GR.tine);
  for (const s of [-1, 1]) Q.plate(frame(B.at(L + 1.4, s * 2.7, 0), B.X, mul(B.Y, s), B.Z), [[-4, -0.9], [1, -1.2], [6.6, -0.7], [9, -1.8], [6, 1.3], [-3, 1.3]], 1.5, W(plate, (q, i) => (q.a > 6.4 ? G[4] : q.b < -0.3 ? G[3] : i)), GR.tine, { bev: 0.9 });
}
export function draw(pose, { hot = 0 } = {}) {
  const Q = new Vol(112, 112, 56, 88), sk = solve(pose, BODY), { che, pel, head } = sk, s = 1 - (pose.sq || 0), br = (pose.br || 0) * 0.25;
  leg(Q, sk.lF, true); leg(Q, sk.lN, false);
  // hips: dark, narrow, a belt, and plates hung from it
  Q.loft(pel, [[-4.4, 3.5, 4.7], [-1.6, 4.1, 5.2], [1.4, 4, 4.9], [3.8, 2.3, 2.7]], dark, GR.pel, { m: 18, e: 0.85 }); Q.loft(pel, [[-5, 4, 5.2], [-3.4, 4.3, 5.5]], W(gold, (q, i) => (Math.abs(q.j - 0.5) < 0.06 ? G[5] : i - 1)), GR.belt, { m: 18, e: 0.8 });
  for (const z of [-1, 1]) { Q.dim = z < 0 ? 1.4 : 0; Q.plate(turn(frame(pel.at(0.4, -3, 5 * z), pel.X, pel.Y, pel.Z), { yaw: 10 * z, roll: -10 * z }), [[-3.4, 0], [3.4, 0], [3.8, 3.4], [0.8, 9.4], [-2.4, 5]], 0.7, W(plate, (q, i) => (q.b > 7 ? G[3] : q.d < 0.7 ? i + 1 : i)), GR.tas, { bev: 1.1 }); } Q.dim = 0;
  Q.plate(frame(pel.at(4, -2.6, 0), pel.Z, pel.Y, pel.X), [[-2, -1], [2, -1], [1.3, 3], [0, 7], [-1.3, 3]], 0.7, plate, GR.belt, { bev: 0.8 });
  // the waist: ribs of the suit; light has found a way down the middle of it
  Q.loft(che, [[-9.6, 4, 5], [-6.4, 3.3, 4.1], [-2.6, 3.6, 4.5]], W(suit, (q, i) => (Math.abs(q.j - 0.5 - Math.sin(q.i * 9) * 0.012) < 0.022 && q.i < 0.72 ? G[q.i < 0.35 ? 5 : 4] : (q.i * 4) % 1 < 0.34 ? 0 : i)), GR.tor, { m: 18, e: 0.9 });
  // the breast: two plates that do not quite meet, wide at the top and cut away under the ribs
  Q.loft(che, [[-16.2 * s, 2.7, 3.6, -0.4], [-15 * s, 4.2, 7.2, 0], [-12.8 * s, 5.6 + br, 8.2, 0.4], [-10.6 * s, 5.6 + br, 7.4, 0.7], [-8.2 * s, 4.2, 5.4, 0.5], [-7 * s, 3.4, 4.3, 0.2]], W(plate, (q, i) => { const f = Math.abs(q.j - 0.5); if (f < 0.03 + q.i * 0.02 && q.i > 0.24) return q.i > 0.5 ? G[5] : U[0]; if (f < 0.24 && Math.abs(q.i - 0.86 + f * 0.9) < 0.045) return edge(q.l - 0.35); if (f < 0.26 && q.i > 0.88 - f * 0.9) return U[q.l > 0.4 ? 2 : 1]; if (Math.abs(f - 0.16) < 0.012 && q.i > 0.2 && q.i < 0.7) return V[0]; return i; }), GR.che, { m: 26, e: 0.78 });
  // the collar stands up round the jaw
  Q.loft(che, [[-18.6 * s, 3.2, 4, 0], [-16.8 * s, 3.4, 4.6, -0.2], [-15 * s, 3.8, 5.4, -0.2]], W(plateD, (q, i) => (q.i < 0.22 ? edge(q.l - 0.2) : Math.abs(q.j - 0.5) < 0.14 ? U[1] : i)), GR.tor, { m: 18, e: 0.8, open: true }); Q.tube([che.at(0, -14 * s, 0), head.at(-0.6, 3, 0)], [2.7, 2.5], dark, GR.tor);
  // the reactor: a cracked lozenge
  const rf = frame(che.at(5.9, -11.6 * s, 0.4), che.Z, che.Y, che.X); Q.plate(rf, [[0, -3.8], [2.3, -0.6], [0, 4.4], [-2.3, -0.6]], 0.8, gold, GR.gem, { bev: 0.8 }); Q.ball(rf, [0, -0.2, 0.6], [1.3, 2.2, 0.9], seam, GR.gem);
  // two fins at the back in place of a pack
  for (const z of [-1, 1]) Q.plate(turn(frame(che.at(-4.6, -13 * s, 2.8 * z), che.X, che.Y, che.Z), { yaw: 16 * z }), [[1.4, -2.4], [-2.8, -4.6], [-4.4, 0.6], [-2.6, 7.4], [0.8, 5.6]], 1, W(plateD, (q, i) => (q.a < -1.6 && q.d < 0.8 ? G[2] : i)), GR.pack, { bev: 1 });
  // the helmet: a wedge, narrow at the crown, its brow a peak; under it a slit that burns
  Q.loft(head, [[-6.6, 1.6, 1.4, -2], [-5.4, 4, 3.2, -1.3], [-3, 5.7, 4.4, -0.5], [-0.6, 6.1, 4.7, 0], [1.4, 5.7, 4.5, 0.4], [3.4, 4.7, 3.9, 0.9], [5.4, 2.9, 2.6, 1.9]], W(plate, (q, i) => { const f = q.j - 0.5, a = Math.abs(f), c = 0.565 - a * 0.42, t = (q.i - c) / (0.085 - a * 0.16); if (a < 0.3 && Math.abs(t) < 1) return K[t < -0.35 ? 3 : t < 0.5 ? (a < 0.16 ? 5 : 4) : 3]; if (a < 0.33 && Math.abs(t) < 1.6) return U[0]; if (a < 0.2 && q.i > c + 0.1) return Math.abs(((a * 30) % 1) - 0.5) < 0.2 && q.i < 0.9 ? U[3] : U[q.l > 0.3 ? 2 : 1]; if (a < 0.028 && q.i < 0.42) return edge(q.l); if (Math.abs(a - 0.3) < 0.014 && q.i > 0.55) return V[0]; return i; }), GR.head, { m: 28, e: 0.86 });
  Q.plate(frame(head.at(3.2, -2.3, 0), head.Z, norm(add(mul(head.Y, 0.75), head.X, 0.72)), head.X), [[-4.4, -1.6], [0, -3], [4.4, -1.6], [2, 1.6], [0, 4], [-2, 1.6]], 0.7, W(plate, (q, i) => (q.d < 0.7 && q.b > -1.4 ? edge(q.l - 0.05) : i)), GR.crest, { bev: 1 });
  // the blades: two a side, one up and back, one down and back. The near upper one is snapped short
  for (const z of [-1, 1]) { Q.dim = z < 0 ? 1.2 : 0; const f = turn(frame(head.at(-0.8, -0.6, 4.2 * z), head.X, head.Y, head.Z), { yaw: 16 * z }), hi = z > 0 ? [[3.6, -0.6], [-0.6, -3.2], [-6.4, -5.2], [-10, -6], [-9.4, -4.6], [-12, -4], [-7.4, -1], [-2.4, 1.4]] : [[3.4, -0.6], [-0.6, -3.4], [-8, -6.6], [-19, -9], [-10.4, -2.8], [-2.4, 1.4]];
    Q.plate(f, hi, 0.8, W(plate, (q, i) => (z > 0 && q.a < -9 ? U[3] : q.a < -15.6 ? G[5] : q.b < -1.5 && q.d < 0.85 ? i + 2 : i - 1)), GR.crest, { bev: 1 }); Q.plate(frame(f.o, f.X, f.Y, f.Z), [[2, 0.6], [-3, 0.8], [-12, 5.6], [-3.4, 4.4], [1.4, 3.2]], 0.7, W(plateD, (q, i) => (q.a < -9.6 ? G[4] : i)), GR.crest, { bev: 0.9 }); Q.ball(f, [0.2, 0.6, 0.7 * z], [1.5, 1.5, 0.8], gold, GR.crest); } Q.dim = 0;
  // the hand he still has
  Q.dim = 1.4; const a = sk.aF, H = bone(a.el, a.hand); Q.tube([a.sh, a.el], [2.8, 2.3], suit, GR.armF); Q.loft(H, [[-2.6, 0.8, 0.9, -1.6], [0, 2.6, 2.6, -0.2], [3, 3, 2.9], [H.len - 1, 2.1, 2.1], [H.len + 0.4, 2.6, 2.5]], W(plate, (q, i) => (q.i > 0.88 ? G[3] : Math.abs(q.j - 0.75) < 0.05 ? V[0] : i)), GR.armF, { m: 14, e: 0.8 }); Q.dim = 0.4; Q.ball(H, [0.2, H.len + 1.6, 0], [1.9, 1.9, 1.9], dark, GR.handF); for (const k of [-1, 0, 1]) Q.tube([H.at(0.2, H.len + 2, k * 1.1), H.at(1.1, H.len + 4, k * 1.2), H.at(0.3, H.len + 5.4, k)], [0.95, 0.8, 0.5], dark, GR.handF); Q.dim = 0;
  pad(Q, a.sh, che, true, a.el); Q.tube([sk.aN.sh, sk.aN.el], [3, 2.6], suit, GR.armN); gun(Q, sk.aN, sk.dir, hot); pad(Q, sk.aN.sh, che, false, sk.aN.el);
  return { Q, sk };
}
export const KEEP = new Set([K[3], K[4], K[5], G[6], G[5]]);
export function render(pose, o) { const r = draw(pose, o), img = r.Q.resolve({ keep: KEEP }); return { img, sk: r.sk, ox: r.Q.ox, oy: r.Q.oy }; }
