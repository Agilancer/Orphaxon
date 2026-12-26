// node tools/look.mjs <painter> <out.png> <scale> name,name...   frames side by side on two grounds
import { Img, C } from '../art/px.mjs'; import { clips } from '../art/man.mjs';
const [who, out, sc = '5', list = ''] = process.argv.slice(2), M = await import('../art/' + who + '.mjs'), all = M.clips ? M.clips() : clips(), names = list ? list.split(',').flatMap((n) => (all[n] ? [n] : Object.keys(all).filter((k) => k.replace(/\.\d+$/, '') === n))) : Object.keys(all);
const W = M.CELL?.[0] || 72, H = M.CELL?.[1] || 76, cols = Math.min(names.length, M.COLS || 8), S = new Img(cols * W, Math.ceil(names.length / cols) * H); const t0 = Date.now();
names.forEach((n, i) => { const x = (i % cols) * W, y = ((i / cols) | 0) * H; S.rect(x, y, W, H, C((i + ((i / cols) | 0)) % 2 ? '#1c2138' : '#28304a')); S.rect(x, y + H - 7, W, 7, C('#3e4a64')); const f = M.render(all[n].pose, all[n]); S.blit(f.img, x + (M.CX || W / 2) - f.ox, y + H - 7 - f.oy - (M.FLY || 0)); });
S.save(out, +sc); console.log(names.length, 'frames', Date.now() - t0, 'ms');
