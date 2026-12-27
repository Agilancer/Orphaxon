// The people in the queue. They stand where they were told to wait. The right hand is shut on whatever it was holding, and
// a thread comes out of it and goes into the floor. They are drawn a step darker than anything that can be fought.
import { P, piece, W, stuff, frame, turn, bone, add, rng, dull } from './kit.mjs'; import { mix } from './vol.mjs'; import { solve } from './man.mjs';
const BODY = { UA: 7.4, FA: 7.6, TH: 13.4, SH: 13, ANK: 2.6, TOR: 14, SHO: 11.8, OUT: 5, HIPW: 2.4, HEAD: 19 };
export function stander(seed, o = {}) {
  const q = rng(900 + seed * 31), old = q() > 0.5, bow = q.r(16, 40), sk = solve({ hip: [0, 26.6 - (old ? 1.4 : 0)], lean: 5 + q.r(0, 12) + (old ? 6 : 0), yaw: q.r(20, 70), yawP: q.r(10, 40), nF: [q.r(-4, -1), 2.6, 0], fF: [q.r(1, 5), 2.6, 0], nH: [q.r(5, 11), q.r(7, 12), 3], fH: [q.r(-1, 3), 14.4, -1], hp: bow, hy: q.r(10, 50) }, BODY), { che, pel, head } = sk;
  const coat = [P.hide, P.rust, P.slate, P.dusk, P.iron][Math.floor(q.r(0, 5))], leg = [P.slate, P.iron, P.hide][Math.floor(q.r(0, 3))], C = stuff(coat, { lo: 0, hi: 4, cuts: [0, 0.4, 0.75, 0.93] }), T = stuff(leg, { lo: 0, hi: 3, cuts: [0.05, 0.5, 0.85] }), S = stuff(P.bone, { lo: 1, hi: 5, cuts: [0, 0.35, 0.7, 0.92] }), hair = stuff(old ? P.bone : P.basalt, { lo: old ? 2 : 0, hi: old ? 5 : 3, cuts: [0.1, 0.5, 0.85] }), long = q() > 0.55, hat = q() > 0.62, open = q() > 0.5;
  return dull(piece(76, 80, 34, 70, (Q) => {
    for (const [l, d] of [[sk.lF, 1], [sk.lN, 0]]) { Q.dim = d; Q.tube([l.root, l.knee, l.ank], [3.3, 2.7, 2.3], T, 1 + d); Q.loft(frame(l.ank), [[-1, 2.2, 2, 0], [1.4, 3.8, 2.2, 1.4], [2.6, 4, 2.3, 1.5]], stuff(P.basalt, { lo: 0, hi: 3 }), 3 + d, { m: 12, e: 0.8 }); } Q.dim = 0;
    const hem = long ? 12 : 3; Q.loft(pel, [[-5, 3.6, 4.4], [0, 4.2, 4.9], [hem, long ? 5 : 4.1, long ? 5.8 : 4.8]], W(C, (p, i) => (Math.abs(p.j - 0.5) < 0.03 ? 0 : i)), 5, { m: 18, e: 0.86 });
    Q.loft(che, [[-13.4, 2.2, 3], [-12, 3.6, 5.6], [-8, 4.2, 5.2], [-1, 3.8, 4.6]], W(C, (p, i) => (open && Math.abs(p.j - 0.5) < 0.09 ? P.bone[p.l > 0.4 ? 4 : 3] : Math.abs(p.j - 0.5) < 0.03 ? 0 : i)), 6, { m: 18, e: 0.86 });
    Q.tube([che.at(0, -13, 0), head.at(0, 2, 0)], [1.8, 1.7], S, 7); Q.ball(head, [0, 0, 0], [3.7, 4.4, 3.4], W(S, (p, i) => (p.p[0] > 0.45 && Math.abs(p.p[1] + 0.05) < 0.14 && Math.abs(Math.abs(p.p[2]) - 0.42) < 0.24 ? 0 : p.p[0] > 0.6 && p.p[1] > 0.4 && p.p[1] < 0.56 ? 1 : p.p[0] > 0.2 && p.p[1] > 0.12 ? i - 1 : i)), 8);
    if (hat) { Q.ball(head, [-0.3, -1.4, 0], [4.7, 4, 4.4], stuff(P.gold, { lo: 0, hi: 3, cuts: [0.1, 0.5, 0.9] }), 9, (p) => p[1] < 0.1); Q.loft(head, [[-1.4, 5.6, 4.6, 0.5], [-0.8, 5.6, 4.6, 0.5]], stuff(P.gold, { lo: 0, hi: 2 }), 9, { m: 16 }); } else Q.ball(head, [-0.8, -0.8, 0], [4.1, 4.5, 3.9], hair, 9, (p) => p[0] < 0.25 - p[1] * 0.4 && p[1] < (long ? 0.9 : 0.35));
    Q.dim = 1; Q.tube([sk.aF.sh, sk.aF.el, sk.aF.hand], [2.5, 2, 1.6], C, 10); Q.ball(frame(sk.aF.hand), [0, 1.4, 0], [1.6, 2, 1.4], S, 11); Q.dim = 0;
    const a = sk.aN, h = a.hand; Q.tube([a.sh, a.el, mix(a.el, h, 0.8)], [2.6, 2.1, 1.7], C, 12); Q.ball(frame(h), [0, 0, 0], [1.9, 1.8, 1.7], S, 13);
    // what it cannot let go of
    const F = frame(h), k = seed % 4; if (k === 0) Q.loft(F, [[-3.4, 2, 2], [1.4, 1.7, 1.7]], stuff(P.iron, { lo: 1, hi: 5 }), 14, { m: 12 }); else if (k === 1) Q.tube([F.at(-3, -1, 1), F.at(8, -3, 1)], [0.9, 0.9], stuff(P.rust, { lo: 1 }), 14); else if (k === 2) { Q.tube([F.at(0, 1, 1), F.at(0.6, 5, 1)], [0.5, 0.5], stuff(P.iron, {}), 14); Q.loft(frame(F.at(0.6, 5, 1)), [[0, 4, 1.8], [7, 4.4, 2]], stuff(P.hide, { lo: 1, hi: 4 }), 14, { m: 10, e: 0.5 }); } else Q.tube([F.at(0, -2, 1), F.at(0, 3, 1)], [1.3, 1.3], stuff(P.bone, { lo: 2 }), 14);
    // the thread
    const g = [h[0] + q.r(-5, 1), 0, 2]; Q.tube([h, mix(h, g, 0.35), add(mix(h, g, 0.7), [2.4, 0, 0]), g], [0.9, 0.7, 0.6, 1], stuff(P.sinew, { lo: 1, hi: 4 }), 15);
  }), o.dull ?? 1); }
