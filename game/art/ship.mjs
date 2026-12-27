// The Small Mercy: a lighter with eighteen seats, seen from in front, squatting on its pad and looking at you.
// The canopy is his visor, twice over; the four blades of the X fold down to make its legs; the intakes hang either side like
// a held breath. He stands on its back to go in: the hatch opens there, over the cord of light that runs it.
// Clips: ship.0-3 idle (the reactor breathes), shipo.0-4 the hatch opening, shipd.0 dark (before it has its heart back).
import { P, INK } from './pal.mjs'; import { hash, vnoise } from './px.mjs'; import { Vol, stuff, frame, turn, add } from './vol.mjs';
const V = P.violet, G = P.gold, U = P.suit, K = P.visor, I_ = P.iron, W = (m, fn) => ({ ...m, fn });
// what eleven years and one landing too many have done: chips, and soot run down from every edge
const wear = (q, i) => { const x = Math.floor(q.x), y = Math.floor(q.y), streak = hash(x >> 1, 3) > 0.7 ? vnoise(x / 2, y / 26, 9) : 0; return i - (hash((x / 3) | 0, (y / 2) | 0, 5) > 0.94 ? 1 : 0) - (streak > 0.56 ? 1 : 0); };
const hull = stuff(V, { lo: 0, hi: 4, cuts: [0, 0.38, 0.7, 0.93], fn: wear }), under = stuff(U, { lo: 0, hi: 4, cuts: [0.1, 0.5, 0.86] }), iron = stuff(I_, { lo: 0, hi: 5, cuts: [0.05, 0.4, 0.72, 0.92] }), gilt = stuff(G, { lo: 1, hi: 5, cuts: [0, 0.4, 0.74, 0.94] });
const edge = (l) => G[l > 0.92 ? 5 : l > 0.62 ? 4 : l > 0.2 ? 3 : 2];
export const DECK = 74;                         // how high his feet stand on its back
export function paint(t = 0, o = {}) {
  const w = 250, h = 132, Q = new Vol(w, h, w / 2, 124), hot = o.dark ? 0 : [0, 1, 2, 1][t], open = o.open || 0, B = frame([0, 0, 0]);
  const pane = o.dark ? K[0] : null;
  // engines behind, wide and low: each an iron mouth in a violet cowl
  for (const s of [-1, 1]) { Q.dim = 0.6; const F = turn(frame([s * 66, -48, -26]), { yaw: s * 6 }); const N = frame(F.o, F.X, F.Z, [-F.Y[0], -F.Y[1], -F.Y[2]]);
    Q.loft(N, [[-34, 16, 17], [-6, 26, 25], [18, 25, 23], [26, 22, 20]], W(hull, (q, i) => { if (q.i > 0.86) return edge(q.l); return Math.abs((q.j * 8) % 1 - 0.5) < 0.03 ? 0 : wear(q, i); }), 1, { m: 32, e: 0.78, open: true });
    Q.dim = 0; Q.loft(N, [[25, 21, 19], [22, 17, 15], [4, 15, 13]], W(iron, (q, i) => (q.i > 0.6 ? 0 : q.i > 0.3 ? 1 : i)), 2, { m: 28, e: 0.8, open: true }); Q.loft(N, [[2, 15, 13], [3, 15, 13]], stuff(I_, { lo: 0, hi: 0 }), 2, { m: 20 });
    for (let k = -2; k <= 2; k++) Q.plate(frame(N.at(k * 6.4, 23, 0), N.X, N.Z, [N.Y[0], N.Y[1], N.Y[2]]), [[-1.6, -16 + Math.abs(k) * 2], [1.6, -16 + Math.abs(k) * 2], [1.6, 16 - Math.abs(k) * 2], [-1.6, 16 - Math.abs(k) * 2]], 1, iron, 3, { bev: 1 });
    if (!o.dark) { Q.ball(N, [0, 5, 0], [12, 1.6, 10], stuff(P.ember, { lo: 1, hi: 1 }), 2); Q.ball(N, [0, 8, 0], [7.4 + hot * 0.8, 3, 6 + hot * 0.8], stuff(P.ember, { glow: 1, hi: 3 + (hot > 1 ? 1 : 0) }), 2); } }
  // the four blades: two swept up and out behind the shoulders, two coming down as the legs
  for (const s of [-1, 1]) { Q.dim = 0.6; const snapped = s > 0; Q.plate(turn(frame([s * 40, -64, -20], [s, 0, 0], [0, 1, 0], [0, 0, 1]), { yaw: 14 }), snapped ? [[-10, 12], [2, -10], [26, -23.5], [37, -28], [35, -21], [45, -22], [38, -12], [34, -4], [22, 8]] : [[-10, 12], [2, -10], [38, -30], [80, -47], [46, -10], [22, 8]], 3, W(hull, (q, i) => (q.b < q.a * -0.52 - 4 && q.d < 1.5 ? edge(q.l) : Math.abs(q.b + q.a * 0.45 - 1) < 0.9 ? 0 : q.a > 74 && !snapped ? G[4] : wear(q, i))), 4, { bev: 3.4 });
    Q.dim = 0; const L = frame([s * 34, -34, 10], [s, 0, 0], [0, 1, 0], [0, 0, 1]);
    Q.plate(turn(L, { yaw: -8 }), [[-8, -12], [10, -15], [40, 2], [58, 24], [52, 30], [34, 14], [10, 6], [-6, 4]], 4, W(hull, (q, i) => (q.b < q.a * 0.62 - 17 && q.d < 1.5 ? edge(q.l - 0.1) : Math.abs(q.b - q.a * 0.42 + 2) < 0.9 ? 0 : wear(q, i))), 5, { bev: 4 });
    // the foot: iron, a sprung toe, and the weight of it in the plate
    Q.tube([[s * 84, -16, 10], [s * 88, -8, 12]], [4.4, 4], iron, 6); Q.loft(frame([s * 90, 0, 12]), [[-7, 9, 7], [-3, 15, 10], [0, 16, 11]], W(iron, (q, i) => (q.i > 0.55 && q.i < 0.66 ? edge(q.l) : i)), 6, { m: 20, e: 0.6 }); Q.tube([[s * 58, -26, 18], [s * 80, -10, 16]], [1.8, 1.8], iron, 6); }
  // the body: a wedge, high in the shoulder, coming down to a beak
  Q.loft(B, [[-76, 16, 14, 0, -14], [-72, 34, 24, 0, -8], [-60, 46, 34, 0, -2], [-46, 46, 40, 0, 2], [-32, 34, 40, 0, 6], [-21, 20, 34, 0, 10], [-15, 9, 24, 0, 14]], W(hull, (q, i) => { const a = Math.abs(q.j - 0.75); if (q.i < 0.05) return U[1]; if (Math.abs(q.i - 0.2) < 0.014) return 0; if (a < 0.008) return 0; if (Math.abs(a - 0.135 + q.i * 0.05) < 0.007 && q.i > 0.2) return 0; if (q.i > 0.86 && q.i < 0.9) return edge(q.l); return wear(q, i); }), 7, { m: 48, e: 0.74 });
  // the two panes, set like his visor: narrow, angry, meeting over the beak
  for (const s of [-1, 1]) { const F = frame([0, -47, 41], [s, 0, -0.34], [0, 1, 0.1], [0.3 * s, 0, 1]); Q.plate(F, [[1.6, 3.4], [2.4, -1], [18, -9], [35, -13.4], [33, -5.4], [20, 1.4], [8, 5]], 1.6, stuff(U, { lo: 0, hi: 2, cuts: [0.3, 0.8] }), 8, { bev: 1.6 }); Q.plate(frame(add(F.o, F.Z, 1.5), F.X, F.Y, F.Z), [[3.8, 2], [4.4, -0.6], [18, -7.2], [32, -11], [30.6, -6.4], [19, -0.2], [8, 3]], 0.8, stuff(K, { fn: (q) => pane ?? (q.d < 0.8 ? K[2] : q.b < q.a * -0.27 - 1 + hot * 0.4 ? K[5] : Math.abs(q.a - 12) < 0.6 || Math.abs(q.a - 22) < 0.6 ? K[0] : K[3]) }), 9, { bev: 0.6 });
    Q.plate(frame([0, -56, 40], [s, 0, -0.34], [0, 1, 0.3], [0.3 * s, -0.3, 1]), [[0, 5.4], [0, -1], [20, -9], [39, -13], [37, -8.6], [19, -2]], 2, W(hull, (q, i) => (q.b > q.a * -0.36 + 2.6 && q.d < 1.5 ? edge(q.l) : i)), 10, { bev: 1.8 }); }
  // the jaw: a grille, the ramp folded up, two lamps, and the number of seats
  Q.plate(frame([0, -30, 45], [1, 0, 0], [0, 1, -0.2], [0, 0.2, 1]), [[-13, -6], [13, -6], [8, 9], [0, 13], [-8, 9]], 2.4, W(under, (q, i) => (q.d < 1.2 ? U[3] : Math.floor(q.b + 40) % 4 === 0 ? 0 : i)), 11, { bev: 1.6 });
  for (const s of [-1, 1]) { Q.ball(frame([s * 21, -33, 42]), [0, 0, 0], [3.6, 3.2, 3], stuff(o.dark ? I_ : G, { glow: 1, hi: o.dark ? 2 : 6 }), 12); Q.loft(frame([s * 21, -33, 41], [1, 0, 0], [0, 0, 1], [0, -1, 0]), [[-3, 5, 4.6], [1, 5, 4.6]], iron, 11, { m: 14, open: true }); }
  // the reactor under the beak, in its cracked housing
  Q.loft(B, [[-19, 8, 8, 0, 34], [-12, 6, 6, 0, 33], [-7, 3, 3, 0, 32]], gilt, 13, { m: 16, e: 0.7 }); if (!o.dark) Q.ball(frame([0, -14, 40]), [0, 0, 0], [3 + hot * 0.3, 4.4 + hot * 0.4, 2.4], stuff(G, { glow: 1, hi: 5 + (hot > 0 ? 1 : 0) }), 13);
  // the back: the deck he stands on, a rail, the hatch in two leaves
  Q.loft(B, [[-DECK - 5, 19, 12, 0, -8], [-DECK, 23, 15, 0, -6]], W(iron, (q, i) => (q.i > 0.6 ? edge(q.l) : i)), 14, { m: 28, e: 0.6 });
  for (const s of [-1, 1]) Q.loft(turn(frame([s * 23, -DECK - 4, -2]), { pitch: s * open * 74 }), [[-3.4, 3, 9, -s * 9], [-1.6, 11, 11, -s * 11], [0, 11.6, 11.6, -s * 11.4]], W(hull, (q, i) => (q.i > 0.7 ? edge(q.l) : i)), 15, { m: 20, e: 0.6 });
  const img = Q.resolve({ keep: new Set([K[4], K[5], G[5], G[6]]), gap: 2.4 });
  return { img, ox: w / 2, oy: 124 };
}
// the number stencilled on the shoulder is drawn at the end, pixel by pixel, or it would not be read
const NUM = { 1: ['01', '11', '01', '01', '01'], 8: ['111', '101', '111', '101', '111'] };
export function ship(put) { const one = (n, t, o) => { const { img, ox, oy } = paint(t, o);
    // hands, low on the flanks, where people who had no number held on as it went up
    for (const [hx, hy, s, n] of [[-30, -37, 1, 9], [32, -39, -1, 13], [27, -29, 1, 6]]) { const M = [[0, 0], [1, 0], [2, 0], [0, 1], [1, 1], [2, 1], [1, 2], [-1, -2], [-1, -1], [0, -3], [0, -2], [1, -4], [1, -3], [2, -3], [2, -2], [4, -1], [3, 0]]; for (let k = 3; k < n; k++) M.push([1, k]); if (n > 7) for (let k = 2; k < n - 3; k++) M.push([2, k]); for (const [a, b] of M) { const X = ox + hx + a * s, Y = oy + hy + b, c = img.d[Y * img.w + X]; if (c && V.includes(c)) img.px(X, Y, P.blood[1]); } } let x = ox - 3; for (const c of '18') { NUM[c].forEach((r, j) => [...r].forEach((b, i) => { if (b === '1' && img.d[(oy - 71 + j) * img.w + x + i]) img.px(x + i, oy - 71 + j, V[5]); })); x += NUM[c][0].length + 1; } put(n, img, ox, oy); };
  for (let t = 0; t < 4; t++) one(`ship.${t}`, t, {}); for (let i = 0; i < 5; i++) one(`shipo.${i}`, 1, { open: i / 4 }); one('shipd.0', 0, { dark: 1 }); }
if (process.argv[1]?.endsWith('ship.mjs')) { const { Img, C } = await import('./px.mjs'); const L = []; ship((n, I, ox, oy) => L.push([n, I, ox, oy])); const pick = ['ship.0', 'shipo.4', 'shipd.0'], S = new Img(260 * 2, 150 * 2, C('#12122e')); pick.forEach((n, i) => { const [, I] = L.find((l) => l[0] === n); S.blit(I, (i % 2) * 260 + 5, Math.floor(i / 2) * 150 + 10); }); S.save(process.argv[2], +(process.argv[3] || 4)); }
