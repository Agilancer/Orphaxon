// node tools/kills.mjs <out dir> [kind ...]   kill each foe with one heavy shot and take two pictures: as it comes apart, and
// what is left. For judging blood and gibs. Kinds: gnawl lumen haulback threnody heir
import fs from 'node:fs'; import { open } from './rig.mjs'; const [out, ...only] = process.argv.slice(2); fs.mkdirSync(out, { recursive: true });
const AT = { gnawl: ['berth', 34, 26], lumen: ['garden', 12, 30], haulback: ['works', 90, 32], threnody: ['garden', 88, 30], heir: ['creche', 40, 30] }, BOSS = ['haulback', 'threnody', 'heir'];
const G = await open({ w: 1280, h: 720 }); await G.start(['missile', 'coils']);
for (const [k, [room, x, y]] of Object.entries(AT)) { if (only.length && !only.includes(k)) continue; await G.room(room, x, y); await G.ev(() => { __O.W.hero.max = __O.W.hero.hp = 299; }); await G.step(BOSS.includes(k) ? 100 : 30);
  await G.ev(async ([k, boss]) => { const w = await import('/src/world.js'), W = __O.W, h = W.hero; let e = boss && W.foes.find((f) => f.kind === k); if (!e) { e = W.foeKinds[k](h.x + 80, h.y - (k === 'lumen' ? 30 : 0), {}); W.foes.push(e); } if (boss) { W.boss = e; h.x = e.x - 90; } __O.step(3, {}); e.hp = 1; w.strikeFoe(e, 20, e.x, e.y - (e.h || 20) * 0.5, { vx: 5, vy: 0, big: true }); }, [k, BOSS.includes(k)]);
  await G.step(BOSS.includes(k) ? 60 : 12); await G.shot(`${out}/${k}_1.png`); await G.step(BOSS.includes(k) ? 190 : 90); await G.shot(`${out}/${k}_2.png`); console.log('took', k); }
if (G.errors.length) console.log(G.errors); await G.done(); process.exit(G.errors.length ? 1 : 0);
