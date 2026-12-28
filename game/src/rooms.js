// The five rooms, as grids. The same grid is stood on by the game and read by the painter (art/rooms.mjs), so what is
// drawn as floor is floor. 0 air, 1 solid, 2 a floor that can be jumped up through, 3 what burns.
export const T = 16, AIR = 0, SOLID = 1, PLAT = 2, HURT = 3, CRACK = 4;
export class Room {
  constructor(id, name, w, h, o) { Object.assign(this, { id, name, w, h, g: new Uint8Array(w * h).fill(1), doors: [], foes: [], items: [], things: [], ...o }); }
  at(x, y) { return x < 0 || x >= this.w ? 1 : y < 0 ? (this.open ? 0 : 1) : y >= this.h ? 1 : this.g[y * this.w + x]; }
  set(x, y, w, h, v) { for (let j = Math.max(0, y); j < Math.min(this.h, y + h); j++) for (let i = Math.max(0, x); i < Math.min(this.w, x + w); i++) this.g[j * this.w + i] = v; return this; }
  carve(x, y, w, h) { return this.set(x, y, w, h, 0); } rock(x, y, w, h) { return this.set(x, y, w, h, 1); } plat(x, y, w) { return this.set(x, y, w, 1, 2); }
  pool(x, y, w, h, d = 2) { this.set(x, y, w, h, 0); return this.set(x, y + d, w, h - d, 3); }
  // a way out: side 'l' or 'r', y the row of its floor. 3 deep, 4 high
  door(side, y, to, o = {}) { const x = side === 'l' ? 0 : this.w - 3; this.carve(x, y - 4, 3, 4); this.doors.push({ side, y, to, x: side === 'l' ? 3 : this.w - 3, ...o }); return this; }
  foe(kind, x, y, o = {}) { this.foes.push({ kind, x, y, ...o }); return this; } item(kind, x, y, o = {}) { this.items.push({ kind, x, y, ...o }); return this; } thing(kind, x, y, o = {}) { this.things.push({ kind, x, y, ...o }); return this; }
}
export const ROOMS = {};
const add = (r) => (ROOMS[r.id] = r);

// 1. where he sets down: open ground under a ringed world, a trench, a scaffold, and the wall of the works
add(new Room('berth', 'Berth Nine', 124, 36, { theme: 'berth', open: true, start: [23, 28], map: [0, 3, 3, 1] }))
  .carve(3, 0, 118, 28).rock(33, 26, 12, 2).rock(37, 24, 6, 2).carve(49, 28, 13, 5).plat(49, 28, 4).plat(58, 28, 4).rock(80, 21, 9, 7).carve(80, 26, 9, 2).rock(101, 0, 23, 20).rock(3, 0, 2, 28)
  .plat(65, 23, 9).plat(73, 18, 6).plat(66, 14, 4).plat(62, 10, 8).plat(91, 24, 5)
  .door('r', 28, 'shaft').item('tank', 65.5, 10).thing('sign', 28, 28, { text: 'berth' }).thing('ship', 17.5, 28)
  .foe('gnawl', 40, 24, { calm: true }).foe('gnawl', 55, 33).foe('gnawl', 69, 23).foe('gnawl', 85, 21).foe('gnawl', 108, 20, { side: 'ceil' }).foe('lumen', 76, 13).foe('lumen', 95, 17);

// 2. the way between: everything hangs off this
add(new Room('shaft', 'The Long Drop', 46, 88, { theme: 'shaft', map: [3, 0, 1, 4] }))
  .carve(3, 4, 40, 80).rock(3, 72, 14, 3).plat(20, 79, 7).plat(20, 75, 5).plat(20, 67, 7).rock(29, 62, 14, 2).plat(17, 58, 8).rock(3, 54, 11, 2).plat(18, 50, 6).rock(27, 46, 16, 3)
  .plat(15, 37, 8).rock(3, 29, 11, 3).plat(19, 22, 8).plat(28, 18, 8).rock(3, 12, 16, 3)
  .door('l', 72, 'berth').door('r', 46, 'garden').door('r', 84, 'works', { lock: 'missile' }).door('l', 12, 'creche')
  .thing('save', 11, 72).item('health', 36, 62).item('ammo', 7, 29)
  .foe('gnawl', 35, 62).foe('gnawl', 8, 54).foe('gnawl', 24, 84).foe('lumen', 24, 60).foe('lumen', 14, 42).foe('gnawl', 33, 49, { side: 'ceil' }).foe('lumen', 28, 26).foe('gnawl', 8, 29);

// 3. what grew where the water got in. A pool, a hill, a high way back, and something that keeps the far end
add(new Room('garden', 'The Lung', 116, 42, { theme: 'garden', map: [4, 1, 3, 1] }))
  .carve(3, 6, 110, 24).pool(18, 30, 16, 7, 3).plat(20, 27, 5).plat(27, 24, 5).rock(40, 26, 13, 4).rock(44, 23, 6, 3).plat(55, 22, 6).pool(56, 30, 13, 7, 3).plat(62, 18, 6).plat(58, 27, 6)
  .rock(27, 13, 31, 3).rock(70, 6, 8, 13).rock(78, 6, 38, 7).rock(3, 6, 10, 5).plat(85, 25, 6).plat(102, 25, 6).plat(93, 21, 7)
  .door('l', 30, 'shaft').thing('gate', 79, 30, { rows: 11, id: 'g1' }).item('missile', 108, 30, { after: 'threnody' }).item('health', 32, 13).item('tank', 46, 13)
  .foe('gnawl', 14, 30).foe('lumen', 26, 19).foe('gnawl', 47, 23).foe('lumen', 58, 14).foe('lumen', 38, 20).foe('gnawl', 50, 16, { side: 'ceil' }).foe('gnawl', 36, 13).foe('threnody', 100, 30, { boss: 'g1' });

// 4. the fires, still lit. Presses that keep time, a crawl under the ducting, and the loader
add(new Room('works', 'The Works', 114, 40, { theme: 'works', map: [4, 3, 3, 1] }))
  .carve(3, 8, 108, 24).pool(16, 32, 11, 7, 3).plat(18, 29, 4).plat(23, 26, 4).rock(30, 8, 22, 15).rock(55, 26, 9, 6).carve(55, 30, 9, 2).pool(66, 32, 13, 7, 3).plat(68, 28, 4).plat(74, 28, 4).rock(80, 8, 34, 4).plat(86, 26, 6).plat(102, 26, 6).rock(76, 8, 6, 11)
  .door('l', 32, 'shaft').thing('press', 34, 23, { t: 0 }).thing('press', 40, 23, { t: 50 }).thing('press', 46, 23, { t: 100 }).thing('gate', 82, 32, { rows: 13, id: 'w1' }).item('coils', 107, 32, { after: 'haulback' }).item('ammo', 59, 26).item('health', 24.5, 26)
  .foe('gnawl', 13, 32).foe('gnawl', 36, 23, { side: 'ceil' }).foe('gnawl', 60, 32).foe('gnawl', 60, 26).foe('lumen', 70, 20).foe('haulback', 101, 32, { boss: 'w1' });

// 5. where it was grown
add(new Room('creche', 'The Creche', 68, 36, { theme: 'creche', map: [1, 0, 2, 1] }))
  .carve(3, 5, 62, 25).plat(10, 25, 8).plat(50, 25, 8).rock(29, 25, 10, 1).plat(20, 20, 7).plat(41, 20, 7).plat(8, 15, 9).plat(51, 15, 9).plat(29, 15, 10)
  .door('r', 30, 'shaft').thing('gate', 63, 30, { rows: 25, id: 'c1' }).foe('heir', 16, 30, { boss: 'c1' });
// where each door comes out
for (const r of Object.values(ROOMS)) for (const d of r.doors) { const o = ROOMS[d.to], e = o.doors.find((q) => q.to === r.id); d.out = { side: e.side, y: e.y }; }
// the big world: made from the plan, a room at a time, the first time each is asked for
import { build } from './build.js'; import { PLAN } from './plan.js';
for (const id of Object.keys(PLAN)) { let r = null; Object.defineProperty(ROOMS, id, { enumerable: false, get: () => (r ||= build(id)) }); }
