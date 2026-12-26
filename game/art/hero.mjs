// Orphaxon. Violet plate over a dark woven suit, gilt edges, a reactor at the breastbone, the right forearm a cannon.
// The two blades swept back off his helmet are the arms of the X; the cut cord at the nape is drawn live by the game.
import { P } from './pal.mjs';
import { Vol, stuff, frame, turn, bone, add, sub, mul, mix, norm } from './vol.mjs';
import { solve, B } from './man.mjs';
const V = P.violet, G = P.gold, U = P.suit, K = P.visor;
const plate = stuff(V, { spec: 0.965, lo: 1, rim: 1, cuts: [-0.05, 0.34, 0.68, 0.9] }), plateD = stuff(V, { lo: 0, hi: 4, cuts: [-0.05, 0.4, 0.8] }), gold = stuff(G, { spec: 0.95, lo: 1, rim: 1, cuts: [-0.15, 0.25, 0.6, 0.86] });
const suit = stuff(U, { lo: 0, hi: 4, cuts: [0, 0.4, 0.78], fn: (q, i) => (q.u !== undefined && (q.u * 9) % 1 < 0.28 ? i - 1 : i) }), dark = stuff(U, { lo: 0, hi: 3, cuts: [0.2, 0.7] }), core = stuff(G, { glow: 1 }), glass = stuff(K, { lo: 1, spec: 0.94, cuts: [0.05, 0.5, 0.82] });
const GR = { legF: 1, bootF: 2, pel: 3, tor: 4, che: 5, legN: 6, bootN: 7, head: 8, crest: 9, jaw: 10, armF: 11, handF: 12, padF: 13, armN: 14, gun: 15, padN: 16, pack: 17, gem: 18, belt: 19, knee: 20 };
const with_ = (m, fn) => ({ ...m, fn });
function leg(Q, l, far) {
  Q.dim = far ? 1.6 : 0; const g = far ? GR.legF : GR.legN, b = far ? GR.bootF : GR.bootN, T = bone(l.root, l.knee), Sh = bone(l.knee, l.ank), L = Sh.len, k = norm(sub(l.knee, mix(l.root, l.ank, 0.5)));
  Q.tube([l.root, mix(l.root, l.knee, 0.45), l.knee], [3.7, 3.3, 2.3], suit, g);
  // the thigh plate, on the outside and ahead
  const F = turn(T, { yaw: 0 }); Q.loft(F, [[2.4, 2.4, 3, 1.4, 0.6], [4.8, 3.2, 3.7, 1.2, 0.5], [8, 2.9, 3.4, 1.2, 0.4], [10.6, 1.9, 2.3, 1.3, 0.2]], with_(plate, (q, i) => (q.i > 0.84 ? G[far ? 2 : 4] : i)), g, { m: 14, e: 0.85 });
  // the boot: a flared greave from knee to ankle, a gold band under the knee, a hard toe
  Q.loft(Sh, [[1.8, 2.9, 3.1, 0.2], [4.4, 3.5, 3.5, -0.4], [8.2, 3, 3.1, -0.5], [L - 2.8, 2.1, 2.3, 0], [L + 0.4, 2.8, 2.7, 0.2]], with_(plate, (q, i) => (q.i < 0.13 ? (q.n[0] > 0 ? G[4] : G[3]) - 0 : q.i > 0.78 && q.i < 0.87 ? V[0] : Math.abs(q.j - 0.5) < 0.06 && q.i > 0.2 && q.i < 0.72 ? i + 1 : i)), b, { m: 14, e: 0.8 });
  Q.ball(bone(l.knee, l.ank), [1.6, -0.2, 0.4], [2.7, 3.3, 3], with_(gold, (q, i) => i), GR.knee);
  const foot = turn(frame(l.ank), { pitch: l.pitch }); Q.loft(turn(foot, { roll: 0 }), [[-1.8, 2.8, 2.6, 0], [0.4, 4.4, 2.8, 1.6], [1.6, 5.4, 3, 2.4], [2.2, 5.6, 3.1, 2.5]], plate, b, { m: 16, e: 0.8 });
  Q.loft(foot, [[2, 5.7, 3.2, 2.5], [3.1, 5.6, 3.1, 2.5]], stuff(U, { lo: 0, hi: 2, cuts: [0.5] }), b, { m: 14, e: 0.8 }); Q.ball(foot, [6.2, 0.9, 0], [1.9, 1.7, 2.6], gold, b); Q.dim = 0;
}
function pad(Q, sh, F, far, el) {   // the pauldron: a shell, a gilt edge, one blade of the X rising off it
  Q.dim = far ? 1.6 : 0; const d = norm(sub(el, sh)), Y = norm(add(mul(F.Y, 1.3), d, 0.8)), f = bone(add(sh, F.Y, -0.6), add(sh, Y, 5), far ? mul(F.Z, -1) : F.Z), g = far ? GR.padF : GR.padN;
  Q.ball(f, [0, 0.8, 0.9], [4.9, 5, 4.2], with_(plate, (q, i) => (q.p[1] > 0.42 ? (q.p[1] < 0.72 ? G[q.l > 0.5 ? 5 : q.l > 0.1 ? 4 : 3] : null) : Math.abs(q.p[1] + 0.02) < 0.09 ? i - 1 : i)), g, (p) => p[1] < 0.72);
  if (!far) Q.plate(frame(f.at(-1.4, -2, 1.6), F.X, F.Y, F.Z), [[2.4, -0.6], [-3, -3.4], [-9, -5.8], [-4.6, 0.4], [-1, 2.4]], 0.9, with_(plate, (q, i) => (q.b < -1.6 && q.d < 0.9 ? G[5] : i)), g, { bev: 1.1 });
  Q.dim = 0;
}
export const muzzle = (sk) => add(sk.aN.hand, sk.dir, 9);
export function gun(Q, a, dir, hot = 0) {
  const F = bone(a.el, a.hand, [0, 0, 1]), L = F.len;
  Q.loft(F, [[-2, 2.6, 2.6], [0.2, 3.7, 3.6], [3.4, 4.1, 4], [5.6, 3.4, 3.4]], with_(plate, (q, i) => (q.i < 0.18 ? G[q.l > 0.4 ? 4 : 2] : i)), GR.gun, { m: 16, e: 0.85 });
  Q.loft(F, [[5.4, 2.9, 2.9], [8.2, 2.9, 2.9]], with_(dark, (q, i) => (q.i > 0.36 && q.i < 0.72 ? G[hot ? 6 : 5] : U[1])), GR.gun, { m: 14 });
  Q.loft(F, [[8, 4.1, 4], [L + 3, 3.9, 3.8], [L + 5.4, 3.1, 3.1]], with_(plate, (q, i) => (q.i < 0.12 ? V[1] : Math.abs(q.j - 0.75) < 0.05 && q.i > 0.2 && q.i < 0.8 ? V[1] : i)), GR.gun, { m: 16, e: 0.85 });
  Q.loft(F, [[L + 5.2, 3.6, 3.6], [L + 7.6, 3.2, 3.2], [L + 8.6, 3.3, 3.3]], with_(gold, (q, i) => (q.i > 0.7 ? Math.max(1, i - 2) : i)), GR.gun, { m: 16, cap: stuff(G, { glow: 1, hi: hot ? 6 : 5 }) });
  Q.plate(frame(F.at(-3.4 * (F.X[1] > 0 || (F.X[1] === 0 && F.X[0] < 0) ? 1 : -1), 6, 0), F.Y, mul(F.X, F.X[1] > 0 || (F.X[1] === 0 && F.X[0] < 0) ? 1 : -1), F.Z), [[-5, -0.2], [-2, -2], [4, -1.8], [8.6, 0.6], [-4, 0.9]], 1.1, gold, GR.gun, { bev: 0.9 });
}
export function draw(pose, { hot = 0 } = {}) {
  const Q = new Vol(104, 104, 52, 84), sk = solve(pose), { che, pel, head } = sk;
  leg(Q, sk.lF, true); leg(Q, sk.lN, false);
  // hips and belt
  Q.loft(pel, [[-4.4, 4, 5.4], [-1.6, 4.5, 5.7], [1.2, 4.4, 5.4], [3.8, 2.6, 3]], with_(plate, (q, i) => (q.i < 0.16 ? U[1] : i)), GR.pel, { m: 18, e: 0.8 });
  Q.loft(pel, [[-4.8, 4.6, 5.9], [-3.2, 4.8, 6.1]], with_(gold, (q, i) => (Math.abs(q.j - 0.5) < 0.07 ? G[6] : i - 1)), GR.belt, { m: 18, e: 0.8 });
  Q.plate(frame(pel.at(4.2, -2, 0), pel.Z, pel.Y, pel.X), [[-2.2, -1], [2.2, -1], [1.3, 5], [-1.3, 5]], 0.8, plate, GR.belt, { bev: 0.8 });
  // the waist: the suit's ribs; the breastplate over it; the collar
  Q.loft(che, [[-9.5, 4.2, 5.4], [-6.5, 3.8, 4.7], [-3, 4.1, 5.1]], with_(suit, (q, i) => ((q.i * 3.4) % 1 < 0.3 ? 0 : i)), GR.tor, { m: 18, e: 0.9 });
  const s = 1 - (pose.sq || 0), br = (pose.br || 0) * 0.25;
  Q.loft(che, [[-15.8 * s, 2.7, 3.4], [-14.6 * s, 4.2, 6.6], [-12.4 * s, 5.4 + br, 7.6, 0.4], [-10 * s, 5.7 + br, 7.4, 0.7], [-7.6 * s, 4.7, 6, 0.4], [-6.4 * s, 3.8, 4.8, 0.2]], with_(plate, (q, i) => { const f = Math.abs(q.j - 0.5); if (q.i > 0.9) return G[q.l > 0.4 ? 4 : 3]; if (f < 0.2 && q.i > 0.3 && Math.abs(f - (q.i - 0.3) * 0.32) < 0.018) return V[0]; return i; }), GR.che, { m: 24, e: 0.82 });
  Q.loft(che, [[-17.4 * s, 3, 3.2, 0.3], [-15 * s, 3.6, 4.6, 0]], stuff(U, { hi: 3, lo: 1, cuts: [0.3, 0.7] }), GR.tor, { m: 16 });
  // the reactor
  const rx = che.at(5.7, -11 * s, 0.4), rf = frame(rx, che.Z, che.Y, che.X); Q.plate(rf, [[0, -3.4], [2.5, -1.2], [2.5, 1.2], [0, 3.4], [-2.5, 1.2], [-2.5, -1.2]], 0.7, gold, GR.gem, { bev: 0.9 }); Q.ball(rf, [0, 0, 0.5], [1.55, 1.8, 0.9], stuff(G, { glow: 1, hi: 6 }), GR.gem);
  // the pack
  for (const z of [-3.1, 3.1]) { const f = frame(che.at(-5.4, -13.4 * s, z), che.X, che.Y, che.Z); Q.loft(f, [[-1.4, 1.6, 1.8], [0.4, 2.4, 2.4], [5.4, 2.3, 2.3], [7.2, 1.6, 1.7]], with_(plateD, (q, i) => (q.i > 0.88 ? G[4] : i)), GR.pack, { m: 12 }); }
  // the helmet: one shell, a wrapped visor under a gilt brow, a jaw guard, the blades
  Q.ball(head, [-0.5, -0.4, 0], [5.9, 5.7, 5], with_(plate, (q, i) => { const [x, y, z] = q.p, t = y + 0.1 - x * 0.1; if (x > 0.02 + Math.abs(z) * 0.0 && t > -0.2 && t < 0.36 && x > 0.1 + (t < 0 ? 0 : t * 0.5)) return K[t < -0.02 ? (q.l > 0.35 ? 4 : 3) : t < 0.16 ? (q.l > 0.5 ? 3 : 2) : 1]; if (x > 0 && t > -0.4 && t < -0.2) return G[q.l > 0.6 ? 5 : 4]; if (Math.abs(z) < 0.1 && y < 0) return i + 1; return i; }), GR.head);
  Q.loft(head, [[1.6, 4.6, 4.3, 0.2], [3.4, 4.3, 3.8, 0.9], [5.2, 2.8, 2.7, 1.2]], with_(plateD, (q, i) => (q.j > 0.42 && q.j < 0.6 && q.i > 0.2 ? U[(q.j * 40) % 2 < 1 ? 0 : 3] : i)), GR.jaw, { m: 16 });
  for (const z of [-1, 1]) { Q.dim = z < 0 ? 1 : 0; const f = turn(frame(head.at(-0.4, -0.8, 4.4 * z), head.X, head.Y, head.Z), { yaw: 14 * z }); Q.plate(f, [[2.6, -0.4], [-1.4, -2.8], [-7, -5.6], [-12, -7.4], [-7, -1.8], [-2.6, 1.6], [0.8, 1.8]], 0.7, with_(plate, (q, i) => (q.a < -7.6 ? G[5] : q.d < 0.8 && q.b < -1 ? i + 1 : i)), GR.crest, { bev: 1 }); Q.ball(f, [0, 0, 0.6 * z], [1.8, 1.8, 0.9], gold, GR.crest); } Q.dim = 0;
  // far arm
  Q.dim = 1.6; const a = sk.aF, W = bone(a.el, a.hand); Q.tube([a.sh, a.el], [2.9, 2.4], suit, GR.armF); Q.loft(W, [[-0.6, 2.7, 2.7], [2.6, 3.1, 3.1], [W.len - 1, 2.4, 2.4], [W.len + 0.2, 2.7, 2.7]], with_(plate, (q, i) => (q.i > 0.84 || q.i < 0.1 ? G[3] : i)), GR.armF, { m: 14 }); Q.dim = 0;
  Q.ball(W, [0.3, W.len + 1.8, 0], [2, 2.4, 1.9], stuff(U, { lo: 1, hi: 4, cuts: [0.3, 0.75] }), GR.handF); pad(Q, a.sh, che, true, a.el);
  // near arm and the cannon
  Q.tube([sk.aN.sh, sk.aN.el], [3.1, 2.7], suit, GR.armN); gun(Q, sk.aN, sk.dir, hot); pad(Q, sk.aN.sh, che, false, sk.aN.el);
  return { Q, sk, img: null };
}
export const KEEP = new Set([K[4], K[5], G[6], G[5]]);
export function render(pose, o) { const r = draw(pose, o), img = r.Q.resolve({ keep: KEEP }); return { img, sk: r.sk, ox: r.Q.ox, oy: r.Q.oy }; }
