// What phone_test.mjs does with the game if it is not told otherwise: starts it, and plays the pad by touch.
// The page is 915 x 412: the stick is wherever the left thumb lands, the buttons are where touch.gd puts them
// (its units are 1080 to the height of the page).
const u = 412 / 1080, W = 915;
export const JUMP = [W - 200 * u, 412 - 190 * u], SHOOT = [W - 440 * u, 412 - 150 * u], USE = [W - 400 * u, 412 - 385 * u], MAP = [W - 173 * u, 110 * u];
export default async (p) => {
  console.log("the title after", (await p.until(/PHONE ready/, 180)).toFixed(0), "s");
  await p.sleep(2500);
  await p.shot("title");
  await p.tap(W / 2, 300);
  for (let i = 0; i < 4; i++) { await p.sleep(2600); await p.shot("orders"); await p.tap(W / 2, 300); }
  await p.sleep(3000);
  console.log("standing:", await p.fps());
  await p.shot("start");
  await p.down(1, 150, 300);                             // the left thumb, and it stays down
  await p.move(1, 200, 300);
  await p.sleep(900);
  await p.down(2, ...JUMP); await p.sleep(260); await p.shot("jump"); await p.up(2);
  console.log("running:", await p.fps());
  for (let i = 0; i < 4; i++) { await p.tap(...SHOOT); await p.sleep(120); }
  await p.shot("shoot");
  await p.sleep(3500);
  await p.up(1);
  await p.sleep(500);
  await p.shot("along");
  await p.tap(...MAP);
  await p.sleep(1200);
  await p.shot("map");
  await p.tap(...MAP);
  await p.sleep(600);
  await p.shot("back");
};
