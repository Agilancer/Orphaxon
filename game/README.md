# Orphaxon, the browser game

Five rooms, five foes and a hero, drawn in 2D and run by an engine written for this game. No Godot, no libraries, no
build step, no downloaded art or sound.

Play it: `node tools/serve.mjs`, then open http://localhost:8123. Any static web host will also do: it needs
`index.html`, `src/` and `assets/`.

| | Keyboard | Gamepad |
|---|---|---|
| Run and aim | Arrows or WASD | Stick |
| Jump | Space, K, Z | A |
| Fire, hold to charge | J, X | X, right bumper |
| Slide, air dash | L, C, Shift | B, right trigger |
| Blade, counter | U, F | Y |
| Missile | I, V | Left bumper |
| Stand and aim | Q | Left trigger |
| Map, pause | M, Esc | View, Menu |

On a phone, hold it sideways: the left thumb runs and aims, the right has the buttons.

## How it is made

`art/` paints every picture from the colour ramps in `art/pal.mjs`: figures are solid forms turned into pixels one
ramp colour at a time (`vol.mjs`), rooms are painted from the same grid the game stands on (`src/rooms.js`).
`node tools/bake.mjs` paints it all again in a few seconds; name a sprite or a room to paint only that.

`src/engine.js` screen, clock, input. `world.js` collision, camera, light, shots. `player.js` the hero. `foes.js` four
foes. `heir.js` the rival. `ui.js` letters, bars, map, menus. `audio.js` all the sound, made as it plays.

## Checks

`reach.mjs` every door and item can be got to. `moves.mjs` his moves, by the keys. `fights.mjs` each foe against a plain
player (`--good` for a careful one). `phone.mjs` thumbs, and frame time. `live.mjs` sound and frame rate. `film.mjs` a
strip of stills from any moment. They need Playwright and Chrome.
