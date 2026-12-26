// node tools/room.mjs <id> <out dir>   paint a room and lay its layers together, whole
import { paint, FAR, MID } from '../art/rooms.mjs'; import { ROOMS, T } from '../src/rooms.js'; import { Img } from '../art/px.mjs'; import { P } from '../art/pal.mjs';
const [id, out] = process.argv.slice(2), t = Date.now(), L = paint(id), r = ROOMS[id], W = r.w * T, H = r.h * T, I = new Img(W, H);
const wrap = (S) => I.rect(0, 0, W, H, (x, y) => S.get(Math.floor(x * (S.w - 1) / W), Math.floor(y * (S.h - 1) / H)));
// far layers are laid at their own scale from the top left of the view that sees them: tiled views of 640 x 360
for (const [S, k] of [[L.far, FAR], [L.mid, MID]]) I.rect(0, 0, W, H, (x, y) => { const cx = Math.min(W - 640, Math.floor(x / 640) * 640), cy = Math.min(H - 360, Math.floor(y / 360) * 360); return S.get(Math.floor(x - cx + cx * k), Math.floor(y - cy + cy * k)); });
I.blit(L.back, 0, 0).blit(L.tiles, 0, 0); for (let y = 0; y < r.h; y++) for (let x = 0; x < r.w; x++) if (r.at(x, y) === 3) I.rect(x * T, y * T, T, T, L.pool === 'lava' ? P.ember[3] : P.acid[2]); I.blit(L.front, 0, 0);
I.save(`${out}/room_${id}.png`); console.log(id, W, H, Date.now() - t, 'ms');
